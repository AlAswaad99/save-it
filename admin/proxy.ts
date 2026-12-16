import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";
import { isActiveAdmin } from "@/lib/admin-access";
import { supabaseEnv } from "@/lib/supabase/env";

type PendingCookie = {
  name: string;
  value: string;
  options?: Parameters<NextResponse["cookies"]["set"]>[2];
};

export async function proxy(request: NextRequest) {
  const env = supabaseEnv();
  const isLogin = request.nextUrl.pathname.startsWith("/login");

  if (!env) {
    if (isLogin) {
      return NextResponse.next();
    }
    const redirectUrl = request.nextUrl.clone();
    redirectUrl.pathname = "/login";
    redirectUrl.search = "";
    return NextResponse.redirect(redirectUrl);
  }

  const pending: PendingCookie[] = [];
  let response = NextResponse.next({ request });
  const supabase = createServerClient(env.url, env.key, {
    cookies: {
      getAll() {
        return request.cookies.getAll();
      },
      setAll(cookiesToSet) {
        pending.splice(0, pending.length, ...cookiesToSet);
        for (const { name, value } of cookiesToSet) {
          request.cookies.set(name, value);
        }
        response = NextResponse.next({ request });
        for (const cookie of pending) {
          response.cookies.set(cookie.name, cookie.value, cookie.options);
        }
      },
    },
  });

  const { data } = await supabase.auth.getUser();
  const user = data.user;
  let activeAdmin = false;
  if (user) {
    const { data: profile } = await supabase
      .from("profiles")
      .select("role, is_active")
      .eq("id", user.id)
      .maybeSingle();
    activeAdmin = isActiveAdmin({
      profile,
      appMetadata: user.app_metadata,
    });
  }

  if (user && !activeAdmin) {
    await supabase.auth.signOut();
  }

  if (activeAdmin && isLogin) {
    return redirectTo(request, "/restaurants", pending);
  }
  if (!activeAdmin && !isLogin) {
    return redirectTo(request, "/login", pending);
  }

  return response;
}

function redirectTo(request: NextRequest, pathname: string, pending: PendingCookie[]) {
  const redirectUrl = request.nextUrl.clone();
  redirectUrl.pathname = pathname;
  redirectUrl.search = "";
  const redirectResponse = NextResponse.redirect(redirectUrl);
  for (const cookie of pending) {
    redirectResponse.cookies.set(cookie.name, cookie.value, cookie.options);
  }
  return redirectResponse;
}

export const config = {
  matcher: ["/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)"],
};
