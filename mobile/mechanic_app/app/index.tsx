import { useState } from 'react';
import '../global.css';
import {
  View,
  Text,
  Image,
  TextInput,
  Pressable,
  KeyboardAvoidingView,
  ScrollView,
  Platform,
  ActivityIndicator,
} from 'react-native';
import { User, Lock, Eye, EyeOff, AlertCircle } from 'lucide-react-native';
import LogoImage from '../assets/logo_app.png';
export default function App() {
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [focused, setFocused] = useState<'username' | 'password' | null>(null);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleLogin = async () => {
    if (!username.trim() || !password) {
      setError('ກະລຸນາປ້ອນຊື່ຜູ້ໃຊ້ ແລະ ລະຫັດຜ່ານ');
      return;
    }
    setError('');
    setLoading(true);
    try {
      // TODO: ເອີ້ນ API ເຂົ້າສູ່ລະບົບຂອງທ່ານຢູ່ບ່ອນນີ້
      await new Promise((r) => setTimeout(r, 1200));
    } catch (e) {
      setError('ຊື່ຜູ້ໃຊ້ ຫຼື ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ');
    } finally {
      setLoading(false);
    }
  };

  const inputClass = (name: 'username' | 'password') =>
    `flex-row items-center rounded-xl border-2 px-4 bg-white ${
      focused === name ? 'border-indigo-950' : 'border-gray-200'
    }`;

  return (
    <KeyboardAvoidingView
      className="flex-1 bg-indigo-950"
      behavior={Platform.OS === 'ios' ? 'padding' : undefined}
    >
      <ScrollView
        contentContainerStyle={{ flexGrow: 1 }}
        keyboardShouldPersistTaps="handled"
        showsVerticalScrollIndicator={false}
      >
        <View className="flex-1 items-center justify-center px-6 py-10">
          {/* Logo */}
          <View className="items-center mb-8">
            <View className="bg-white rounded-full p-4 shadow-lg">
              <Image
                source={LogoImage}
                style={{ width: 90, height: 90 }}
                resizeMode="contain"
              />
            </View>
            <Text className="text-white text-3xl font-bold mt-5">
              ຍິນດີຕ້ອນຮັບ
            </Text>
            <Text className="text-indigo-200 mt-1">
              ເຂົ້າສູ່ລະບົບເພື່ອສືບຕໍ່
            </Text>
          </View>

          {/* Card */}
          <View
            className="w-full bg-white rounded-3xl p-6"
            style={{ maxWidth: 420 }}
          >
            {/* Error */}
            {error !== '' && (
              <View className="flex-row items-center bg-red-50 border border-red-600 rounded-xl px-4 py-3 mb-4">
                <AlertCircle size={18} color="#dc2626" style={{ marginRight: 8 }} />
                <Text className="flex-1 text-red-600 text-sm">{error}</Text>
              </View>
            )}

            {/* Username */}
            <Text className="text-indigo-950 font-semibold mb-2">
              ຊື່ຜູ້ໃຊ້
            </Text>
            <View className={inputClass('username')}>
              <User
                size={20}
                color={focused === 'username' ? '#1e1b4b' : '#9ca3af'}
                style={{ marginRight: 8 }}
              />
              <TextInput
                className="flex-1 py-3 text-indigo-950"
                style={{ outlineStyle: 'none' } as any}
                placeholder="ປ້ອນຊື່ຜູ້ໃຊ້"
                placeholderTextColor="#9ca3af"
                value={username}
                onChangeText={setUsername}
                autoCapitalize="none"
                autoCorrect={false}
                onFocus={() => setFocused('username')}
                onBlur={() => setFocused(null)}
              />
            </View>

            {/* Password */}
            <Text className="text-indigo-950 font-semibold mb-2 mt-4">
              ລະຫັດຜ່ານ
            </Text>
            <View className={inputClass('password')}>
              <Lock
                size={20}
                color={focused === 'password' ? '#1e1b4b' : '#9ca3af'}
                style={{ marginRight: 8 }}
              />
              <TextInput
                className="flex-1 py-3 text-indigo-950"
                style={{ outlineStyle: 'none' } as any}
                placeholder="ປ້ອນລະຫັດຜ່ານ"
                placeholderTextColor="#9ca3af"
                value={password}
                onChangeText={setPassword}
                secureTextEntry={!showPassword}
                autoCapitalize="none"
                onFocus={() => setFocused('password')}
                onBlur={() => setFocused(null)}
                onSubmitEditing={handleLogin}
              />
              <Pressable onPress={() => setShowPassword((s) => !s)} hitSlop={10}>
                {showPassword ? (
                  <EyeOff size={20} color="#1e1b4b" />
                ) : (
                  <Eye size={20} color="#1e1b4b" />
                )}
              </Pressable>
            </View>

            {/* Forgot password */}
            <Pressable className="self-end mt-3">
              <Text className="text-red-600 text-sm font-semibold">
                ລືມລະຫັດຜ່ານ?
              </Text>
            </Pressable>

            {/* Login button */}
            <Pressable
              onPress={handleLogin}
              disabled={loading}
              className={`mt-6 rounded-xl py-4 items-center ${
                loading ? 'bg-red-600' : 'bg-red-700'
              }`}
              style={({ pressed }) => ({ opacity: pressed ? 0.85 : 1 })}
            >
              {loading ? (
                <ActivityIndicator color="#ffffff" />
              ) : (
                <Text className="text-white text-base font-bold">
                  ເຂົ້າສູ່ລະບົບ
                </Text>
              )}
            </Pressable>

            {/* Register */}
            <View className="flex-row justify-center mt-5">
              <Text className="text-gray-500">ຍັງບໍ່ມີບັນຊີ? </Text>
              <Pressable>
                <Text className="text-red-600 font-bold">ສະໝັກສະມາຊິກ</Text>
              </Pressable>
            </View>
          </View>

          <Text className="text-indigo-300 text-xs mt-8">
            © 2026 Mechanic App
          </Text>
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}