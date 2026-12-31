/**
 * اللمة الحلوة — Backend intermediary (Cloudflare Worker)
 *
 * Architecture decision:
 * - Firebase Auth/Realtime Database (group-afc70 / group-afc70-default-rtdb)
 *   may be called directly from the APK when
 *   protected by strict Firebase Security Rules.
 * - Every secret or privileged operation MUST go through this Worker:
 *   Telegram bot token, Supabase service-role key, media moderation,
 *   signed/temporary media URLs, admin notifications and role changes.
 * - Never place a bot token, service-role key, Firebase service-account
 *   key or any other secret inside the APK.
 *
 * Required Worker secrets (set with `wrangler secret put`, never commit):
 *   FIREBASE_PROJECT_ID=group-afc70
 *   FIREBASE_DATABASE_URL (exact Console URL; do not guess region)
 *   SUPABASE_URL
 *   SUPABASE_SERVICE_ROLE_KEY
 *   SUPABASE_MEDIA_BUCKET
 *   TELEGRAM_BOT_TOKEN
 *   TELEGRAM_ADMIN_CHAT_ID
 *   MEDIA_SIGNING_SECRET
 */

const json = (body, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store",
    },
  });

async function verifyFirebaseIdToken(request, env) {
  const header = request.headers.get("authorization") || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : "";
  if (!token || !env.FIREBASE_PROJECT_ID) return null;

  // Production implementation should verify the JWT signature against
  // Google's public keys and check aud/iss/exp. This placeholder fails
  // closed until that verifier is wired for the chosen Firebase project.
  return null;
}

async function requireUser(request, env) {
  const user = await verifyFirebaseIdToken(request, env);
  if (!user) throw new Response("Unauthorized", { status: 401 });
  return user;
}

async function requireAdmin(request, env) {
  const user = await requireUser(request, env);
  // Role must come from verified custom claims or a server-side Firestore
  // lookup performed by the Worker. Never trust a role sent by the APK.
  if (user.role !== "admin") throw new Response("Forbidden", { status: 403 });
  return user;
}

async function signedMediaUrl(env, objectPath) {
  if (!env.SUPABASE_URL || !env.SUPABASE_SERVICE_ROLE_KEY) {
    throw new Error("Supabase secrets are not configured");
  }
  const bucket = env.SUPABASE_MEDIA_BUCKET || "media";
  const response = await fetch(
    `${env.SUPABASE_URL}/storage/v1/object/sign/${bucket}/${objectPath}`,
    {
      method: "POST",
      headers: {
        apikey: env.SUPABASE_SERVICE_ROLE_KEY,
        authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
        "content-type": "application/json",
      },
      body: JSON.stringify({ expiresIn: 300 }),
    },
  );
  if (!response.ok) throw new Error("Could not sign media URL");
  const data = await response.json();
  return `${env.SUPABASE_URL}/storage/v1${data.signedURL}`;
}

async function notifyAdmin(env, text) {
  if (!env.TELEGRAM_BOT_TOKEN || !env.TELEGRAM_ADMIN_CHAT_ID) return;
  await fetch(`https://api.telegram.org/bot${env.TELEGRAM_BOT_TOKEN}/sendMessage`, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({
      chat_id: env.TELEGRAM_ADMIN_CHAT_ID,
      text,
      disable_web_page_preview: true,
    }),
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    try {
      if (url.pathname === "/health") {
        return json({ ok: true, service: "sweet-gathering-backend" });
      }

      if (url.pathname === "/media/signed-url" && request.method === "POST") {
        await requireUser(request, env);
        const { objectPath, postStatus } = await request.json();
        if (!objectPath || postStatus !== "approved") {
          return json({ error: "Media is not approved" }, 403);
        }
        return json({ url: await signedMediaUrl(env, objectPath), expiresIn: 300 });
      }

      if (url.pathname === "/admin/review-post" && request.method === "POST") {
        await requireAdmin(request, env);
        const { postId, decision } = await request.json();
        if (!postId || !["approved", "rejected"].includes(decision)) {
          return json({ error: "Invalid review decision" }, 400);
        }
        // TODO after Firebase project selection:
        // 1) Update Realtime Database post status server-side.
        // 2) Move/copy approved media from review storage to final storage.
        // 3) Write an audit-log entry.
        await notifyAdmin(env, `Sweet Gathering: post ${postId} -> ${decision}`);
        return json({ ok: true, postId, decision });
      }

      if (url.pathname === "/admin/review-publisher" && request.method === "POST") {
        await requireAdmin(request, env);
        const { requestId, userId, decision } = await request.json();
        if (!requestId || !userId || !["approved", "rejected"].includes(decision)) {
          return json({ error: "Invalid publisher decision" }, 400);
        }
        // TODO: update request + user role server-side and audit the action.
        await notifyAdmin(
          env,
          `Sweet Gathering: publisher request ${requestId} -> ${decision}`,
        );
        return json({ ok: true, requestId, userId, decision });
      }

      return json({ error: "Not found" }, 404);
    } catch (error) {
      if (error instanceof Response) return error;
      return json({ error: "Backend error" }, 500);
    }
  },
};
