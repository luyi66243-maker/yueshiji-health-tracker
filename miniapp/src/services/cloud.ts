import type { CollectionName } from "../types/database";

const LOCAL_DB_KEY = "h5_db";

function getStorageValue(key: string): string {
  if (typeof uni !== "undefined" && typeof uni.getStorageSync === "function") {
    const value = uni.getStorageSync(key);
    return typeof value === "string" ? value : "";
  }
  if (typeof wx !== "undefined" && typeof wx.getStorageSync === "function") {
    const value = wx.getStorageSync(key);
    return typeof value === "string" ? value : "";
  }
  if (typeof localStorage !== "undefined") {
    return localStorage.getItem(key) || "";
  }
  return "";
}

function setStorageValue(key: string, value: string): void {
  if (typeof uni !== "undefined" && typeof uni.setStorageSync === "function") {
    uni.setStorageSync(key, value);
    return;
  }
  if (typeof wx !== "undefined" && typeof wx.setStorageSync === "function") {
    wx.setStorageSync(key, value);
    return;
  }
  if (typeof localStorage !== "undefined") {
    localStorage.setItem(key, value);
  }
}

class H5Database {
  private data: Record<string, any[]> = {};
  private _orderByField: string = "";
  private _orderByDir: string = "asc";

  constructor() {
    const saved = getStorageValue(LOCAL_DB_KEY);
    if (saved) {
      try {
        this.data = JSON.parse(saved);
      } catch (e) {
        this.data = {};
      }
    }
  }

  private save() {
    setStorageValue(LOCAL_DB_KEY, JSON.stringify(this.data));
  }

  collection(name: string) {
    if (!this.data[name]) {
      this.data[name] = [];
      this.save();
    }
    return new H5Collection(this, name);
  }
}

class H5Collection {
  private db: H5Database;
  private name: string;
  private _where: Record<string, any> = {};
  private _limit: number | null = null;
  private _orderByField: string = "";
  private _orderByDir: string = "asc";

  constructor(db: H5Database, name: string) {
    this.db = db;
    this.name = name;
  }

  where(query: Record<string, any>) {
    this._where = { ...this._where, ...query };
    return this;
  }

  limit(n: number) {
    this._limit = n;
    return this;
  }

  orderBy(field: string, order: string) {
    this._orderByField = field;
    this._orderByDir = order;
    return this;
  }

  async get() {
    const items = (this.db as any).data[this.name] || [];
    let result = items.filter((item: any) => {
      for (const [key, value] of Object.entries(this._where)) {
        if (item[key] !== value) return false;
      }
      return true;
    });
    if (this._orderByField) {
      result.sort((a: any, b: any) => {
        const aVal = a[this._orderByField] || "";
        const bVal = b[this._orderByField] || "";
        if (this._orderByDir === "desc") {
          return bVal > aVal ? 1 : bVal < aVal ? -1 : 0;
        }
        return aVal > bVal ? 1 : aVal < bVal ? -1 : 0;
      });
    }
    if (this._limit !== null) {
      result = result.slice(0, this._limit);
    }
    return { data: result };
  }

  async add({ data }: { data: any }) {
    const item = { ...data, _id: Date.now().toString(36) + Math.random().toString(36).substr(2, 5) };
    (this.db as any).data[this.name].push(item);
    (this.db as any).save();
    return { _id: item._id };
  }

  doc(id: string) {
    return {
      update: async ({ data }: { data: any }) => {
        const items = (this.db as any).data[this.name] || [];
        const idx = items.findIndex((item: any) => item._id === id);
        if (idx > -1) {
          items[idx] = { ...items[idx], ...data };
          (this.db as any).save();
        }
      },
      remove: async () => {
        const items = (this.db as any).data[this.name] || [];
        (this.db as any).data[this.name] = items.filter((item: any) => item._id !== id);
        (this.db as any).save();
      }
    };
  }
}

let h5Db: H5Database | null = null;

let initialized = false;
let fallbackToLocal = false;

function ensureH5Db(): H5Database {
  if (!h5Db) {
    h5Db = new H5Database();
  }
  return h5Db;
}

function isCollectionMissingError(error: unknown): boolean {
  const code = (error as { errCode?: number; code?: number })?.errCode ?? (error as { code?: number })?.code;
  const msg = String((error as { errMsg?: string; message?: string })?.errMsg || (error as { message?: string })?.message || "");
  return code === -502005 || msg.includes("DATABASE_COLLECTION_NOT_EXIST") || msg.includes("DbOrTableNotExist");
}

function getCloudCollection(name: string) {
  return wx.cloud.database().collection(name);
}

class UnifiedCollection {
  private name: string;
  private _where: Record<string, any> = {};
  private _limit: number | null = null;
  private _orderByField: string = "";
  private _orderByDir: string = "asc";

  constructor(name: string) {
    this.name = name;
  }

  where(query: Record<string, any>) {
    this._where = { ...this._where, ...query };
    return this;
  }

  limit(n: number) {
    this._limit = n;
    return this;
  }

  orderBy(field: string, order: string) {
    this._orderByField = field;
    this._orderByDir = order;
    return this;
  }

  private buildQuery(col: any) {
    let query = col.where(this._where);
    if (this._orderByField) {
      query = query.orderBy(this._orderByField, this._orderByDir);
    }
    if (this._limit !== null) {
      query = query.limit(this._limit);
    }
    return query;
  }

  private async execute<T>(runner: (collectionRef: any) => Promise<T>): Promise<T> {
    if (fallbackToLocal) {
      return runner(ensureH5Db().collection(this.name));
    }
    try {
      return await runner(getCloudCollection(this.name));
    } catch (error) {
      if (isCollectionMissingError(error)) {
        fallbackToLocal = true;
        return runner(ensureH5Db().collection(this.name));
      }
      throw error;
    }
  }

  async get() {
    return this.execute(async (col) => this.buildQuery(col).get());
  }

  async add({ data }: { data: any }) {
    return this.execute(async (col) => col.add({ data }));
  }

  doc(id: string) {
    return {
      update: async ({ data }: { data: any }) => {
        return this.execute(async (col) => col.doc(id).update({ data }));
      },
      remove: async () => {
        return this.execute(async (col) => col.doc(id).remove());
      }
    };
  }
}

export function initCloud() {
  if (initialized) return;
  if (typeof wx !== "undefined" && wx.cloud) {
    wx.cloud.init({
      env: "cloud1-d1gci38g437a61649",
      traceUser: true
    });
    initialized = true;
    return;
  }
  h5Db = new H5Database();
  initialized = true;
}

export function db() {
  initCloud();
  if (fallbackToLocal || h5Db) {
    return ensureH5Db().collection.bind(ensureH5Db());
  }
  return wx.cloud.database().collection.bind(wx.cloud.database());
}

export function collection(name: CollectionName) {
  initCloud();
  if (fallbackToLocal || h5Db) {
    return ensureH5Db().collection(name) as any;
  }
  if (typeof wx !== "undefined" && wx.cloud) {
    return new UnifiedCollection(name) as any;
  }
  return ensureH5Db().collection(name) as any;
}