import { useState } from "react";
import { loginUser, registerUser } from "../services/authService";

export function useAuth() {
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState("");

  async function submit(credentials, mode) {
    setIsLoading(true);
    setError("");
    try {
      const result = await (mode === "login" ? loginUser(credentials) : registerUser(credentials));
      if (mode === "login" && result?.authenticated === false) {
        throw new Error(result.message);
      }
      return result;
    } catch (requestError) {
      setError(requestError.message);
      return null;
    } finally {
      setIsLoading(false);
    }
  }

  return { submit, isLoading, error, clearError: () => setError("") };
}
