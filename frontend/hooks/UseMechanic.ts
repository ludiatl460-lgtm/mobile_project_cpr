"use client";
import { useEffect } from "react";
import { UseMechanicStore } from "@/stores/UseMechanicStore";

export const UseMechanic =() => {
   const store = UseMechanicStore();
   useEffect(() => {
      store.getAllMechanic();
   }, []);

   return {
     mechanic_pending: store.mechanics_pending,
     mechanic_approved: store.mechanics_approved,
     mechanic_returned: store.mechanics_returned,
     mechanic_rejected: store.mechanics_rejected,
     loading: store.loading,
     error: store.error,
     ApproveMechanic: store.ApproveMechanic,
     RejectMechanic: store.RejectMechanic,
   }
}