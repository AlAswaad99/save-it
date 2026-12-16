type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

export type PushSend = {
  ok: boolean;
  invalidTokens: string[];
  error: string | null;
};

export function fcmAccount(): ServiceAccount | null {
  const raw = Deno.env.get("FCM_SERVICE_ACCOUNT") ?? "";
  if (raw === "") {
    return null;
  }
  try {
    const parsed = JSON.parse(raw) as ServiceAccount;
    if (!parsed.project_id || !parsed.client_email || !parsed.private_key) {
      return null;
    }
    return parsed;
  } catch {
    return null;
  }
}

export async function sendPush(
  account: ServiceAccount,
  tokens: string[],
  message: { title: string; body: string; data: Record<string, string> },
): Promise<PushSend> {
  if (tokens.length === 0) {
    return { ok: true, invalidTokens: [], error: null };
  }

  let access: string;
  try {
    access = await accessToken(account);
  } catch (error) {
    return { ok: false, invalidTokens: [], error: errorText(error) };
  }

  const invalidTokens: string[] = [];
  const errors: string[] = [];
  for (const token of tokens) {
    const result = await sendOne(account.project_id, access, token, message);
    if (result.invalid) {
      invalidTokens.push(token);
    } else if (!result.ok) {
      errors.push(result.error ?? "fcm failed");
    }
  }

  return {
    ok: errors.length === 0,
    invalidTokens,
    error: errors[0] ?? null,
  };
}

async function sendOne(
  projectId: string,
  access: string,
  token: string,
  message: { title: string; body: string; data: Record<string, string> },
): Promise<{ ok: boolean; invalid: boolean; error: string | null }> {
  let response: Response;
  try {
    response = await fetch(
      `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${access}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          message: {
            token,
            notification: { title: message.title, body: message.body },
            data: message.data,
            android: {
              priority: "HIGH",
              notification: { channel_id: "orders" },
            },
            apns: { payload: { aps: { sound: "default" } } },
          },
        }),
      },
    );
  } catch (error) {
    return { ok: false, invalid: false, error: errorText(error) };
  }

  if (response.ok) {
    return { ok: true, invalid: false, error: null };
  }
  const body = await response.text();
  const invalid = response.status === 404 || /UNREGISTERED|NOT_FOUND/.test(body);
  return {
    ok: false,
    invalid,
    error: `fcm ${response.status}`,
  };
}

async function accessToken(account: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = base64Url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claim = base64Url(JSON.stringify({
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  }));
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(account.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(`${header}.${claim}`),
  );
  const assertion = `${header}.${claim}.${base64Url(signature)}`;
  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  if (!response.ok) {
    throw new Error(`google token ${response.status}`);
  }
  const json = await response.json() as { access_token?: string };
  if (!json.access_token) {
    throw new Error("google token missing");
  }
  return json.access_token;
}

function pemToDer(pem: string): ArrayBuffer {
  const body = pem
    .replace("-----BEGIN PRIVATE KEY-----", "")
    .replace("-----END PRIVATE KEY-----", "")
    .replace(/\s/g, "");
  const binary = atob(body);
  const bytes = new Uint8Array(binary.length);
  for (let index = 0; index < binary.length; index += 1) {
    bytes[index] = binary.charCodeAt(index);
  }
  return bytes.buffer;
}

function base64Url(value: string | ArrayBuffer): string {
  const bytes = typeof value === "string"
    ? new TextEncoder().encode(value)
    : new Uint8Array(value);
  let text = "";
  for (const byte of bytes) {
    text += String.fromCharCode(byte);
  }
  return btoa(text).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
}

function errorText(error: unknown): string {
  return error instanceof Error ? error.message : "send failed";
}
