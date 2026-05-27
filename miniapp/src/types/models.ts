export type CyclePhase = "经期" | "卵泡期" | "排卵期" | "黄体期";

export interface UserProfile {
  _id?: string;
  openid: string;
  nickname: string;
  avatarUrl?: string;
  birthday?: string;
  height?: number;
  weight?: number;
  bodyFatPercentage?: number;
  healthGoal: string;
  cycleLength: number;
  periodLength: number;
  flowLevel: string;
  lastPeriodDate?: string;
  hasAnemia: boolean;
  hasDysmenorrhea: boolean;
  hasCompletedOnboarding: boolean;
  workSchedule: string;
  restDays: number[];
  workType: string;
  regionType: string;
  dailyCheckInTime: string;
  morningPushTime: string;
  eveningPushTime: string;
  enableLifestylePush: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface CycleRecord {
  _id?: string;
  openid: string;
  startDate: string;
  endDate?: string;
  flowLevel: string;
  symptoms: string[];
  notes?: string;
  createdAt: string;
}

export interface DailyLog {
  _id?: string;
  openid: string;
  date: string;
  moodScore: number;
  symptoms: string[];
  notes?: string;
  flowLevel?: string;
  createdAt: string;
}

export interface HealthMetric {
  _id?: string;
  openid: string;
  metricType: string;
  value: number;
  unit: string;
  recordDate: string;
  category: string;
  createdAt: string;
}

export interface ContentFavorite {
  _id?: string;
  openid: string;
  articleId: string;
  createdAt: string;
}
