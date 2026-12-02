import React from "react";
import { Text, TextProps } from "react-native";

interface AppTextProps extends TextProps {
  className?: string;
}

export function AppText({ className = "", ...props }: AppTextProps) {
  return <Text style={{fontFamily: "Noto Sans Lao"}} className={`${className}`} {...props} />;
}