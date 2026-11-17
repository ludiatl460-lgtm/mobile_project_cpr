import React from 'react'
import { View, Text } from 'react-native'
import { useMechanic } from 'hooks/useMechanic'
export default function Home() {
  const {mechanic} = useMechanic();
  return (
    <View className='h-screen w-full flex bg-red-400 items-center justify-center'>
       <Text className='text-5xl text-white font-bold'>Hello {mechanic?.laoName} {mechanic?.engName}</Text>
       
    </View>
  )
}
