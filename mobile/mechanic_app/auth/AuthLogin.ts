import api from "api/axios";
import {router} from "expo-router"
export const AuthLogin = async(username: string, password: string) => {
  try {
    const res = await api.post("/auth/login", {username, password});
    localStorage.setItem("token", res.data.access_token);
    localStorage.setItem("user", res.data.user);
    localStorage.setItem("role", res.data.user.role);
    localStorage.setItem("userID", res.data.user.id);
    localStorage.setItem("profileId", res.data.user.profileId);
    router.push("/main");
    return res.data;   
  } catch (e: any) {
    console.error(e);
    throw e;
  }
}