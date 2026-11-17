"use client";
import { UseAdminStore } from "@/stores/UseAdminStore";
import { useEffect, useState, useMemo } from "react";

export const useAdmin = () => {
   const store = UseAdminStore();
   const [searchItem, setSearchItem] = useState("");
   useEffect(()=> {
         store.getAllAdmin();
   },[]);

   const filterAdmin = useMemo(()=>{
      return store.admins.filter((item) => 
        item.id?.toLowerCase().includes(searchItem.toLowerCase()) || 
        item.name.toLowerCase().includes(searchItem.toLowerCase()) ||
        item.gender.toLowerCase().includes(searchItem.toLowerCase()) || 
        item.contact.toLowerCase().includes(searchItem.toLowerCase()) ||
        item.email.toLowerCase().includes(searchItem.toLowerCase()) ||
        item.user?.username.toLowerCase().includes(searchItem.toLowerCase())
      );
   }, [searchItem, store.admins])

   return {
     admins: filterAdmin,
     error: store.error,
     loading: store.loading,
     createAdmin: store.createAdmin,
     updateAdmin: store.updateAdmin,
     deleteAdmin: store.deleteAdmin,
     searchItem,
     setSearchItem
   }
}