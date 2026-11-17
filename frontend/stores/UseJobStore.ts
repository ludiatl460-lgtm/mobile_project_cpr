import {create} from "zustand";
import { Job } from "@/@types/Job";
import { getAllJob, createJob, deletJob, updateJob } from "@/services/JobService";

interface JobState {
    jobs: Job[];
    error: string | null;
    loading: boolean;

    getAllJob: ()=> Promise<void>;
    createJob: (job: Job) => Promise<void>;
    updateJob: (id: string, job: Job) => Promise<void>;
    deleteJob: (id: string) => Promise<void>;
}

export const UseJobStore = create<JobState>((set) =>( {
         jobs: [],
         error: null,
         loading: false,
         getAllJob: async() => {
           try {
               set({loading: true});
               const data: Job[] = await getAllJob();
               set({loading: false, jobs: data});  
           } catch (e: any) {
                 set({loading: false, error: e});
           }
         },
         createJob: async(job: Job) => {
            try {
               const newJob: Job = await createJob(job);
               set((state) => ({
                jobs: [...state.jobs, newJob]
               }));
            } catch (e: any) {
                set({error: e});
            }
         },
         updateJob: async(id: string, job: Job) => {
            try {
                const updated: Job = await updateJob(id, job);
                set((state)=>({
                    jobs: state.jobs.map((item) => item.id === id ? updated : item)
                }));
            } catch (e: any) {
                set({error: e});
            }
         },
         deleteJob: async(id: string) => {
            try {
                await deletJob(id);
                set((state)=>({
                    jobs: state.jobs.filter((item) => item.id !== id)
                }))
            } catch (e: any) {
                set({error: e});
            }
         }
}))