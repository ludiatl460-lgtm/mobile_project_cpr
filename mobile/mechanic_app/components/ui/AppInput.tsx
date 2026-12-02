import React from "react";
import { TextInput, TextInputProps } from "react-native";

interface AppInputProps extends TextInputProps {
  className?: string;
}

export function AppInput({ className = "", style, ...props }: AppInputProps) {
  return (
    <TextInput
      style={[{ fontFamily: "Noto Sans Lao" }, style]}
      className={className}
      {...props}
    />
  );
}