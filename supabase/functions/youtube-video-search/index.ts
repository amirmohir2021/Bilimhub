
import "@supabase/functions-js/edge-runtime.d.ts";
import { withSupabase } from "@supabase/server";

const MAX_BODY_LENGTH = 10_000;
const YOUTUBE_TIMEOUT_MS = 15_000;
const ALLOWED_LANGUAGES = ["uz", "ru", "en"] as const;

type SupportedLanguage = typeof ALLOWED_LANGUAGES[number];

interface SearchBody {
  query?: unknown;
  maxResults?: unknown;
  language?: unknown;
  pageToken?: unknown;
}

interface YouTubeVideo {
  videoId: string;
  title: string;
  description: string;
  channelTitle: string;
  publishedAt: string | null;
  thumbnailUrl: string | null;
  videoUrl: string;
}

interface YouTubeSearchResponse {
  items?: unknown;
  pageInfo?: {
    totalResults?: number;
  };
  nextPageToken?: string;
  error?: {
    errors?: Array<{
      reason?: string;
    }>;
  };
}

function isRecord(
  value: unknown,
): value is Record<string, unknown> {
  return (
    value !== null &&
    typeof value === "object" &&
    !Array.isArray(value)
  );
}

function isSupportedLanguage(
  value: unknown,
): value is SupportedLanguage {
  return (
    typeof value === "string" &&
    ALLOWED_LANGUAGES.includes(value as SupportedLanguage)
  );
}

function getString(
  value: unknown,
  fallback = "",
): string {
  return typeof value === "string" ? value : fallback;
}

function getThumbnail(
  value: unknown,
): string | null {
  if (!isRecord(value)) {
    return null;
  }

  for (const quality of ["high", "medium", "default"]) {
    const thumbnail = value[quality];

    if (
      isRecord(thumbnail) &&
      typeof thumbnail.url === "string"
    ) {
      return thumbnail.url;
    }
  }

  return null;
}

function mapYouTubeVideos(
  items: unknown,
): YouTubeVideo[] {
  if (!Array.isArray(items)) {
    return [];
  }

  const videos: YouTubeVideo[] = [];

  for (const item of items) {
    if (!isRecord(item) || !isRecord(item.id)) {
      continue;
    }

    const videoId = item.id.videoId;

    if (
      typeof videoId !== "string" ||
      !/^[a-zA-Z0-9_-]{11}$/.test(videoId)
    ) {
      continue;
    }

    const snippet = isRecord(item.snippet)
      ? item.snippet
      : {};

    const thumbnails = isRecord(snippet.thumbnails)
      ? snippet.thumbnails
      : {};

    videos.push({
      videoId,
      title: getString(snippet.title),
      description: getString(snippet.description),
      channelTitle: getString(snippet.channelTitle),
      publishedAt:
        typeof snippet.publishedAt === "string"
          ? snippet.publishedAt
          : null,
      thumbnailUrl: getThumbnail(thumbnails),
      videoUrl: `https://www.youtube.com/watch?v=${videoId}`,
    });
  }

  return videos;
}

function getYouTubeErrorReason(
  value: unknown,
): string {
  if (!isRecord(value) || !isRecord(value.error)) {
    return "";
  }

  const errors = value.error.errors;

  if (!Array.isArray(errors) || !isRecord(errors[0])) {
    return "";
  }

  return getString(errors[0].reason);
}

export default {
  fetch: withSupabase(
    { auth: "user" },
    async (req, ctx) => {
      // 1. Faqat POST so'rovlariga ruxsat.
      if (req.method !== "POST") {
        return Response.json(
          { error: "Faqat POST so'rovi qabul qilinadi." },
          {
            status: 405,
            headers: {
              Allow: "POST",
              "Cache-Control": "no-store",
            },
          },
        );
      }

      // 2. Foydalanuvchini aniqlash.
      const userId = ctx.userClaims?.id;

      if (!userId) {
        return Response.json(
          { error: "Foydalanuvchi aniqlanmadi." },
          { status: 401 },
        );
      }

      // 3. Administrator rolini RLS orqali tekshirish.
      const { data: adminRole, error: roleError } =
        await ctx.supabase
          .from("user_roles")
          .select("role")
          .eq("user_id", userId)
          .eq("role", "administrator")
          .maybeSingle();

      if (roleError) {
        console.error(
          "Administrator tekshiruvida xatolik:",
          roleError.message,
        );

        return Response.json(
          { error: "Administrator huquqini tekshirishda xatolik." },
          { status: 500 },
        );
      }

      if (!adminRole) {
        return Response.json(
          { error: "Bu amal faqat administrator uchun." },
          { status: 403 },
        );
      }

      // 4. So'rov hajmini tekshirish.
      const contentLengthHeader =
        req.headers.get("content-length");

      if (contentLengthHeader !== null) {
        const contentLength = Number(contentLengthHeader);

        if (
          !Number.isSafeInteger(contentLength) ||
          contentLength < 0
        ) {
          return Response.json(
            { error: "So'rov hajmi noto'g'ri." },
            { status: 400 },
          );
        }

        if (contentLength > MAX_BODY_LENGTH) {
          return Response.json(
            { error: "So'rov hajmi juda katta." },
            { status: 413 },
          );
        }
      }

      // 5. JSON ma'lumotlarini xavfsiz o'qish.
      let body: SearchBody;

      try {
        const rawBody = await req.text();

        const actualSize = new TextEncoder()
          .encode(rawBody).byteLength;

        if (actualSize > MAX_BODY_LENGTH) {
          return Response.json(
            { error: "So'rov hajmi juda katta." },
            { status: 413 },
          );
        }

        const parsed: unknown = JSON.parse(rawBody);

        if (!isRecord(parsed)) {
          return Response.json(
            { error: "JSON obyekt ko'rinishida bo'lishi kerak." },
            { status: 400 },
          );
        }

        body = parsed as SearchBody;
      } catch {
        return Response.json(
          { error: "So'rov JSON formatida bo'lishi kerak." },
          { status: 400 },
        );
      }

      // 6. Qidiruv matnini tekshirish.
      const query =
        typeof body.query === "string"
          ? body.query.trim()
          : "";

      if (query.length < 2 || query.length > 100) {
        return Response.json(
          {
            error:
              "Qidiruv matni 2–100 belgi oralig'ida bo'lishi kerak.",
          },
          { status: 400 },
        );
      }

      // 7. Natijalar sonini tekshirish.
      const maxResults =
        body.maxResults === undefined
          ? 10
          : body.maxResults;

      if (
        typeof maxResults !== "number" ||
        !Number.isInteger(maxResults) ||
        maxResults < 1 ||
        maxResults > 20
      ) {
        return Response.json(
          {
            error:
              "maxResults 1 dan 20 gacha butun son bo'lishi kerak.",
          },
          { status: 400 },
        );
      }

      // 8. Tilni tekshirish.
      const language =
        body.language === undefined
          ? "uz"
          : body.language;

      if (!isSupportedLanguage(language)) {
        return Response.json(
          { error: "Til uz, ru yoki en bo'lishi kerak." },
          { status: 400 },
        );
      }

      // 9. Sahifalash tokenini tekshirish.
      const pageToken =
        body.pageToken === undefined
          ? ""
          : body.pageToken;

      if (
        typeof pageToken !== "string" ||
        pageToken.length > 1000
      ) {
        return Response.json(
          { error: "Sahifa tokeni noto'g'ri." },
          { status: 400 },
        );
      }

      // 10. YouTube API kalitini olish.
      const apiKey = Deno.env.get("YOUTUBE_API_KEY");

      if (!apiKey) {
        console.error(
          "YOUTUBE_API_KEY Supabase Secrets'da topilmadi.",
        );

        return Response.json(
          { error: "YouTube xizmati hozircha sozlanmagan." },
          { status: 503 },
        );
      }

      // 11. YouTube qidiruv parametrlarini tayyorlash.
      const params = new URLSearchParams({
        part: "snippet",
        type: "video",
        q: query,
        maxResults: String(maxResults),
        safeSearch: "strict",
        regionCode: "UZ",
        relevanceLanguage: language,
        order: "relevance",
        videoEmbeddable: "true",
        key: apiKey,
      });

      if (pageToken) {
        params.set("pageToken", pageToken);
      }

      // 12. YouTube API so'rovi.
      const controller = new AbortController();

      const timeoutId = setTimeout(
        () => controller.abort(),
        YOUTUBE_TIMEOUT_MS,
      );

      try {
        const youtubeResponse = await fetch(
          `https://www.googleapis.com/youtube/v3/search?${params}`,
          {
            method: "GET",
            signal: controller.signal,
          },
        );

        if (!youtubeResponse.ok) {
          const errorData: unknown = await youtubeResponse
            .json()
            .catch(() => null);

          const reason = getYouTubeErrorReason(errorData);

          console.error(
            "YouTube API xatosi:",
            youtubeResponse.status,
            reason,
          );

          if (
            reason === "quotaExceeded" ||
            reason === "dailyLimitExceeded"
          ) {
            return Response.json(
              {
                error: "YouTube qidiruvining kunlik limiti tugadi.",
              },
              { status: 429 },
            );
          }

          return Response.json(
            { error: "YouTube qidiruvida xatolik yuz berdi." },
            { status: 502 },
          );
        }

        // 13. YouTube javobini tekshirish.
        const rawResult: unknown = await youtubeResponse.json();

        if (!isRecord(rawResult)) {
          return Response.json(
            { error: "YouTube javobi noto'g'ri formatda." },
            { status: 502 },
          );
        }

        const result = rawResult as YouTubeSearchResponse;
        const videos = mapYouTubeVideos(result.items);

        const totalResults =
          typeof result.pageInfo?.totalResults === "number" &&
          Number.isFinite(result.pageInfo.totalResults)
            ? result.pageInfo.totalResults
            : videos.length;

        const nextPageToken =
          typeof result.nextPageToken === "string"
            ? result.nextPageToken
            : null;

        // 14. Natijalarni administratorga qaytarish.
        // Hozircha ma'lumotlar bazasiga yozilmaydi.
        return Response.json(
          {
            success: true,
            query,
            totalResults,
            resultsCount: videos.length,
            nextPageToken,
            videos,
          },
          {
            headers: {
              "Cache-Control": "no-store",
            },
          },
        );
      } catch (error) {
        if (
          error instanceof Error &&
          error.name === "AbortError"
        ) {
          console.error(
            "YouTube API so'rovi vaqt tugashi sabab to'xtatildi.",
          );

          return Response.json(
            {
              error:
                "YouTube xizmati javob berishi uchun vaqt tugadi.",
            },
            { status: 504 },
          );
        }

        console.error(
          "YouTube qidiruv ulanish xatosi:",
          error,
        );

        return Response.json(
          { error: "YouTube xizmatiga ulanishda xatolik yuz berdi." },
          { status: 502 },
        );
      } finally {
        clearTimeout(timeoutId);
      }
    },
  ),
};
