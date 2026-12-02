import { View,Image, Pressable, } from 'react-native'
import { AppText  } from 'components/ui/AppText'
import { AppInput } from 'components/ui/AppInput';
import LogoApp from "../../assets/logo_app.png";
import { Menu } from 'lucide-react-native';
export default function Main() {
  return (
    <View className='flex-1 w-full justify-start'>
       <View className='flex flex-row justify-between items-center px-2 bg-indigo-950'>
           <View className='flex flex-row gap-3 items-center'>
            <Image source={LogoApp} className='w-full max-w-[40px] max-h-[40px]'/>
            <AppText className='text-white font-bold text-xl'>Heroman</AppText>
          </View>
          <Pressable className='p-2 m-3 rounded-lg border-2 border-white hover:scale-95'>
             <Menu className='text-white'/>
          </Pressable>
       </View>
       <View className='grid grid-cols-2'>
          
       </View>
    </View>
  )
}