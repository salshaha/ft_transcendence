
import { useEffect, useState } from "react";
import { useAuth } from "../../hooks/useAuth";
import {
  getMicrosoftAuthStatus,
  startMicrosoftLogin,
} from "../../services/authService";
import PasswordInput from "./PasswordInput";

const initialValues = {
  first_name: "",
  last_name: "",
  student_id: "",
  email: "",
  password: "",
};

export default function LoginForm({
  onAuthenticated,
  onForgotPassword,
  notice = "",
}) {
  const [mode, setMode] = useState("login");
  const [values, setValues] = useState(initialValues);
  const [success, setSuccess] = useState("");
  const [acceptedTerms, setAcceptedTerms] = useState(false);
  const [microsoftConfigured, setMicrosoftConfigured] = useState(false);
  const [microsoftError, setMicrosoftError] = useState("");

  const { submit, isLoading, error, clearError } = useAuth();
  const isLogin = mode === "login";

  // Check whether all required fields are completed
  const validEmail = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(
    values.email.trim()
  );

  const isFormComplete = isLogin
    ? validEmail && values.password.length >= 8
    : values.first_name.trim() !== "" &&
      values.last_name.trim() !== "" &&
      validEmail &&
      values.password.length >= 8 &&
      values.student_id.trim() !== "" &&
      acceptedTerms;

  useEffect(() => {
    getMicrosoftAuthStatus()
      .then((status) =>
        setMicrosoftConfigured(Boolean(status.configured))
      )
      .catch(() => setMicrosoftConfigured(false));

    const query = new URLSearchParams(window.location.search);
    const authError = query.get("microsoft_error");

    if (authError) {
      setMicrosoftError(authError);
      window.history.replaceState(
        {},
        document.title,
        window.location.pathname
      );
    }
  }, []);

  function changeMode(nextMode) {
    setMode(nextMode);
    setSuccess("");
    setMicrosoftError("");
    setAcceptedTerms(false);
    clearError();
  }

  function handleChange(event) {
    setValues((current) => ({
      ...current,
      [event.target.name]: event.target.value,
    }));

    if (error) clearError();
    if (microsoftError) setMicrosoftError("");
  }

  async function handleSubmit(event) {
    event.preventDefault();

    if (!isFormComplete || isLoading) {
      return;
    }

    const result = await submit(values, mode);

    if (!result) return;

    if (isLogin) {
      onAuthenticated?.(result.user);
      setSuccess("You are signed in!");
    } else {
      setSuccess("Your account is ready!");
    }
  }

  return (
    <div className="form-shell">
      <div className="mobile-brand">
        <span className="brand-mark">N</span> Team-Platform
      </div>

      <div className="form-heading">
        <p className="eyebrow">YOUR SPACE AWAITS</p>

        <h2>
          {isLogin
            ? "Welcome back."
            : "Create your account."}
        </h2>

        <p>
          {isLogin
            ? "Sign in to pick up where you left off."
            : "Join a community built around your goals."}
        </p>
      </div>

      <div
        className="mode-switch"
        role="tablist"
        aria-label="Authentication mode"
      >
        <button
          className={isLogin ? "active" : ""}
          onClick={() => changeMode("login")}
          role="tab"
          aria-selected={isLogin}
          type="button"
        >
          Sign in
        </button>

        <button
          className={!isLogin ? "active" : ""}
          onClick={() => changeMode("register")}
          role="tab"
          aria-selected={!isLogin}
          type="button"
        >
          Sign up
        </button>
      </div>

      <form onSubmit={handleSubmit} noValidate>
        {!isLogin && (
          <label>
            First name
            <input
              name="first_name"
              value={values.first_name}
              onChange={handleChange}
              placeholder="Your first name"
              required
            />
          </label>
        )}

        {!isLogin && (
          <label>
            Last name
            <input
              name="last_name"
              value={values.last_name}
              onChange={handleChange}
              placeholder="Your last name"
              required
            />
          </label>
        )}

        <label>
          Email address
          <input
            name="email"
            type="email"
            value={values.email}
            onChange={handleChange}
            placeholder="you@example.com"
            required
          />
        </label>

        <PasswordInput
          key={isLogin ? "login-password" : "register-password"}
          name="password"
          value={values.password}
          onChange={handleChange}
          placeholder="At least 8 characters"
          minLength={8}
          autoComplete={
            isLogin ? "current-password" : "new-password"
          }
          required
        />

        {!isLogin && (
          <label>
            Student ID
            <input
              name="student_id"
              value={values.student_id}
              onChange={handleChange}
              placeholder="Your student ID"
              required
            />
          </label>
        )}

        {!isLogin && (
          <p className="role-note">
            Student accounts can sign up here. Instructor accounts
            are created by an administrator.
          </p>
        )}

        {isLogin && (
          <button
            className="auth-link justify-self-end"
            type="button"
            onClick={onForgotPassword}
          >
            Forgot password?
          </button>
        )}

        {/* Mandatory Terms and Privacy Policy agreement */}
        {!isLogin && (
          <div
            style={{
              display: "flex",
              alignItems: "flex-start",
              justifyContent: "flex-start",
              gap: "10px",
              width: "100%",
              margin: "12px 0",
            }}
          >
            <input
              type="checkbox"
              checked={acceptedTerms}
              onChange={(event) =>
                setAcceptedTerms(event.target.checked)
              }
              required
              style={{
                width: "16px",
                height: "16px",
                minWidth: "16px",
                flexShrink: 0,
                margin: "3px 0 0 0",
                cursor: "pointer",
                accentColor: "#397d78",
              }}
            />

            <span
              style={{
                display: "block",
                flex: 1,
                minWidth: 0,
                fontSize: "13px",
                lineHeight: "20px",
                textAlign: "left",
              }}
            >
              I have read and agree to the{" "}
              <a
                href="?view=terms-of-service"
                target="_blank"
                rel="noopener noreferrer"
                style={{
                  color: "#397d78",
                  textDecoration: "underline",
                }}
              >
                Terms of Service
              </a>{" "}
              and{" "}
              <a
                href="?view=privacy-policy"
                target="_blank"
                rel="noopener noreferrer"
                style={{
                  color: "#397d78",
                  textDecoration: "underline",
                }}
              >
                Privacy Policy
              </a>.
            </span>
          </div>
        )}

        {(error || microsoftError) && (
          <p className="form-message error" role="alert">
            {error || microsoftError}
          </p>
        )}

        {(success || notice) && (
          <p className="form-message success" role="status">
            {success || notice}
          </p>
        )}

        <button
          className="submit-button"
          type="submit"
          disabled={isLoading || !isFormComplete}
        >
          {isLoading
            ? "Please wait..."
            : isLogin
              ? "Continue to Team-Platform  →"
              : "Create my account  →"}
        </button>

        {isLogin && microsoftConfigured && (
          <button
            type="button"
            className="microsoft-button"
            onClick={startMicrosoftLogin}
          >
            Sign in with Microsoft
          </button>
        )}
      </form>

      {isLogin && (
        <p className="legal">
          By continuing, you agree to our{" "}
          <a href="?view=terms-of-service">
            Terms of Service
          </a>{" "}
          and{" "}
          <a href="?view=privacy-policy">
            Privacy Policy
          </a>.
        </p>
      )}
    </div>
  );
}
