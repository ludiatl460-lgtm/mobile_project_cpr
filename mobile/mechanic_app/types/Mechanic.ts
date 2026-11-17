import { Job } from "./Job";
import { User } from "./User";


export interface Mechanic {
  id?: string;
  laoName: string;
  laoLastName?: string | null;
  engName: string;
  engLastName?: string | null;
  gender: string;
  birth: Date;
  presentAddress: string;
  bornAddress: string;
  jobId?: string | null;
  job?: Job | null;
  skill?: string | null;
  cv: string;
  experience: number;
  portfolio: string[];
  documentType: DocumentType;
  documentNo: string;
  issueDate: Date;
  expiryDate: Date;
  documentImage: string[];
  certificate?: string | null;
  status: string;
  rejectedRemark?: string | null;
  createdAt: string;
  updatedAt: Date;
  userId?: string | null;
  user?: User | null;
  email: string;
  tel: string;
  isActive: boolean;
  profile?: string | null;
}