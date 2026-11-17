import { useEffect } from "react";
import { useMechanicStore } from "store/MechanicStore";

export const useMechanic =() => {
  const store = useMechanicStore()
  useEffect(()=> {
         store.getMechanicById("6ae9f85d0a069dbf7ad4f764");
  },[

  ])
  return {
    mechanic: store.mechanic,
    error: store.error,
    loading: store.loading
  }
}