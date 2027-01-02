const config = window.SMARTEJ_ADMIN_CONFIG || {};
const statusNode = document.querySelector("#login-status");
const sessionStatus = document.querySelector("#session-status");
const loginPanel = document.querySelector("#login-panel");
const sessionPanel = document.querySelector("#session-panel");
const form = document.querySelector("#login-form");
const signInButton = document.querySelector("#sign-in");
const resetButton = document.querySelector("#reset-password");
const signOutButton = document.querySelector("#sign-out");

let supabase = null;
let authSubscription = null;
let membershipCheck = 0;
let signingOut = false;

function setStatus(node, message, isError = false) {
  node.textContent = message;
  node.setAttribute("role", isError ? "alert" : "status");
}

function showLogin() {
  loginPanel.classList.remove("hidden");
  sessionPanel.classList.add("hidden");
}

function showSession(user, membership) {
  loginPanel.classList.add("hidden");
  sessionPanel.classList.remove("hidden");
  document.querySelector("#account-email").textContent = user.email || "Authenticated account";
  document.querySelector("#account-role").textContent = membership.role;
  document.querySelector("#account-org").textContent = "Organization ID: " + membership.org_id;
}

async function verifyMembership(user) {
  const checkId = ++membershipCheck;
  try {
    const { data, error } = await supabase
      .from("org_memberships")
      .select("id,org_id,role,status")
      .eq("user_id", user.id)
      .eq("status", "active")
      .limit(2);

    if (checkId !== membershipCheck || signingOut) return;
    if (error) {
      showLogin();
      setStatus(statusNode, "Access could not be verified. Please try again or contact the Founder.", true);
      return;
    }
    if (!data || data.length !== 1 || !["founder", "manager", "staff"].includes(data[0].role)) {
      await supabase.auth.signOut();
      if (checkId !== membershipCheck) return;
      showLogin();
      setStatus(statusNode, "This account has no single active admin membership. Contact the Founder.", true);
      return;
    }
    showSession(user, data[0]);
    setStatus(sessionStatus, "");
  } catch {
    if (checkId !== membershipCheck) return;
    showLogin();
    setStatus(statusNode, "Access verification is temporarily unavailable. Please try again.", true);
  }
}

async function init() {
  if (!config.supabaseUrl || !config.supabaseAnonKey) {
    setStatus(statusNode, "Backend is not configured yet. No login is active on this site.", true);
    form.querySelectorAll("input,button").forEach((el) => { el.disabled = true; });
    resetButton.disabled = true;
    return;
  }

  let createClient;
  try {
    ({ createClient } = await import("https://esm.sh/@supabase/supabase-js@2.49.1"));
    supabase = createClient(config.supabaseUrl, config.supabaseAnonKey, {
      auth: { autoRefreshToken: true, persistSession: true, detectSessionInUrl: true }
    });
  } catch {
    setStatus(statusNode, "Could not load the secure authentication client. Please try again later.", true);
    return;
  }

  const { data: { session }, error } = await supabase.auth.getSession();
  if (error) {
    setStatus(statusNode, "Could not verify the current session. Please sign in again.", true);
  } else if (session) {
    await verifyMembership(session.user);
  }

  authSubscription = supabase.auth.onAuthStateChange((event, nextSession) => {
    if (event === "SIGNED_OUT" || !nextSession) {
      membershipCheck++;
      signingOut = false;
      showLogin();
      return;
    }
    if (event === "SIGNED_IN" || event === "TOKEN_REFRESHED" || event === "USER_UPDATED") {
      setTimeout(() => {
        if (nextSession && !signingOut) verifyMembership(nextSession.user);
      }, 0);
    }
  }).data.subscription;
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!supabase || !form.reportValidity()) return;
  signInButton.disabled = true;
  setStatus(statusNode, "Signing in…");
  const email = document.querySelector("#email").value.trim();
  const password = document.querySelector("#password").value;
  try {
    const { data, error } = await supabase.auth.signInWithPassword({ email, password });
    if (error || !data.user) {
      setStatus(statusNode, "Sign-in failed. Check your details or contact the Founder.", true);
      return;
    }
    await verifyMembership(data.user);
  } catch {
    setStatus(statusNode, "Sign-in is temporarily unavailable. Please try again later.", true);
  } finally {
    signInButton.disabled = false;
  }
});

resetButton.addEventListener("click", async () => {
  if (!supabase) return;
  const email = document.querySelector("#email").value.trim();
  if (!email) {
    setStatus(statusNode, "Enter your invited email address first.", true);
    document.querySelector("#email").focus();
    return;
  }
  resetButton.disabled = true;
  setStatus(statusNode, "Requesting password reset…");
  try {
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      redirectTo: location.origin + location.pathname
    });
    setStatus(statusNode,
      error ? "Password reset could not be requested. Contact the Founder." : "If the account is registered, a reset email will be sent.",
      Boolean(error)
    );
  } catch {
    setStatus(statusNode, "Password reset is temporarily unavailable. Please try again later.", true);
  } finally {
    resetButton.disabled = false;
  }
});

signOutButton.addEventListener("click", async () => {
  if (!supabase || signingOut) return;
  signingOut = true;
  signOutButton.disabled = true;
  setStatus(sessionStatus, "Signing out…");
  try {
    const { error } = await supabase.auth.signOut();
    if (error) {
      signingOut = false;
      setStatus(sessionStatus, "Sign-out failed. Please try again.", true);
      return;
    }
    membershipCheck++;
    showLogin();
    setStatus(statusNode, "You have been signed out.");
    setStatus(sessionStatus, "Signed out.");
  } catch {
    signingOut = false;
    setStatus(sessionStatus, "Sign-out is temporarily unavailable. Please try again.", true);
  } finally {
    signOutButton.disabled = false;
  }
});

window.addEventListener("pagehide", () => authSubscription?.unsubscribe());
init();
