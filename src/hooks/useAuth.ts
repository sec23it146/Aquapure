import { useState, useEffect } from "react";
import { supabase } from "@/integrations/supabase/client";

interface AuthUser {
  id: string;
  email: string;
  name: string;
}

interface AuthState {
  user: AuthUser | null;
  session: any | null;
  loading: boolean;
  isAdmin: boolean;
}

export type AppRole = "admin" | "user";

export function useAuth() {
  const [authState, setAuthState] = useState<AuthState>({
    user: null,
    session: null,
    loading: true,
    isAdmin: false,
  });

  useEffect(() => {
    // Get current session
    supabase.auth.getSession().then(({ data: { session } }) => {
      if (session?.user) {
        const user: AuthUser = {
          id: session.user.id,
          email: session.user.email ?? "",
          name: session.user.user_metadata?.name ?? session.user.email?.split("@")[0] ?? "",
        };
        setAuthState({
          user,
          session,
          loading: false,
          isAdmin: user.email.includes("admin"),
        });
      } else {
        setAuthState({ user: null, session: null, loading: false, isAdmin: false });
      }
    });

    // Listen for auth state changes
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      if (session?.user) {
        const user: AuthUser = {
          id: session.user.id,
          email: session.user.email ?? "",
          name: session.user.user_metadata?.name ?? session.user.email?.split("@")[0] ?? "",
        };
        setAuthState({
          user,
          session,
          loading: false,
          isAdmin: user.email.includes("admin"),
        });
      } else {
        setAuthState({ user: null, session: null, loading: false, isAdmin: false });
      }
    });

    return () => subscription.unsubscribe();
  }, []);

  const signIn = async (email: string, password: string) => {
    const { data, error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) return { error };
    return { error: null };
  };

  const signUp = async (email: string, password: string, name?: string) => {
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: { name: name ?? email.split("@")[0] },
      },
    });
    if (error) return { error };
    return { error: null };
  };

  const signOut = async () => {
    await supabase.auth.signOut();
    // Clear all local storage and session storage
    localStorage.clear();
    sessionStorage.clear();
    // Force redirect to auth page
    window.location.href = "/auth";
    return { error: null };
  };

  return { ...authState, signIn, signUp, signOut };
}