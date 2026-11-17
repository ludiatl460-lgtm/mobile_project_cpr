"use client";
import { UseJobStore } from "@/stores/UseJobStore";
import { useEffect , useMemo, useState} from "react";

export const UseJob = () => {
   const store = UseJobStore();
   const [seaarchItem, setSearchItem] = useState("")
   useEffect(()=> {
         store.getAllJob();
   }, []);

   const filteredJob = useMemo(()=>{
    return store.jobs.filter((item) => 
       item.id?.toLowerCase().includes(seaarchItem.toLowerCase()) || 
       item.name.toLowerCase().includes(seaarchItem.toLowerCase())
     );
   }, [seaarchItem, store.jobs])

   return {
     jobs: filteredJob,
     error: store.error,
     isLoading: store.loading,
     createJob: store.createJob,
     updateJob: store.updateJob,
     deleteJob: store.deleteJob,
     seaarchItem,
     setSearchItem
   }
}