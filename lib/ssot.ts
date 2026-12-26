// Kiến thức cốt lõi "Tablen SSOT": các file data/**/Tablen SSOT - *.md do tác vụ đọc
// Tablen ghi ra. Chat nạp NGUYÊN VĂN các file này vào prompt ở mọi lượt (không qua
// RAG), nên: (1) thông tin nền của từng dự án luôn có mặt, không phụ thuộc may rủi
// của truy hồi; (2) file SSOT mới có hiệu lực ngay sau khi deploy, không cần lập lại
// chỉ mục embedding. Phần dữ liệu lớn (QnA, bảng giá, mô tả ảnh) vẫn đi qua RAG.
import { readdir, readFile } from 'fs/promises';
import path from 'path';

export type SsotProject = 'villa' | 'phuDinh' | 'other';
export interface SsotDoc {
  project: SsotProject;
  file: string; // đường dẫn tương đối trong data/
  text: string;
}

const PREFIX = 'Tablen SSOT - ';
const MAX_CHARS_PER_DOC = 24000; // chặn file phình to bất thường làm vỡ ngân sách token
let cache: { at: number; docs: SsotDoc[] } | null = null;

async function walk(dir: string, out: string[] = []): Promise<string[]> {
  let entries: import('fs').Dirent[] = [];
  try {
    entries = await readdir(dir, { withFileTypes: true });
  } catch {
    return out;
  }
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) await walk(full, out);
    else if (e.name.startsWith(PREFIX) && e.name.toLowerCase().endsWith('.md')) out.push(full);
  }
  return out;
}

export async function loadSsotDocs(): Promise<SsotDoc[]> {
  if (cache && Date.now() - cache.at < 5 * 60 * 1000) return cache.docs;
  const root = path.join(process.cwd(), 'data');
  const docs: SsotDoc[] = [];
  for (const full of (await walk(root)).sort()) {
    try {
      const rel = path.relative(root, full).replace(/\\/g, '/');
      let text = (await readFile(full, 'utf-8')).trim();
      if (!text) continue;
      if (text.length > MAX_CHARS_PER_DOC) text = text.slice(0, MAX_CHARS_PER_DOC) + '\n\n[... đã rút ngắn ...]';
      const project: SsotProject = rel.startsWith('02_Villa-NyAh/') ? 'villa' : rel.startsWith('01_NyAh-PhuDinh/') ? 'phuDinh' : 'other';
      docs.push({ project, file: rel, text });
    } catch {}
  }
  cache = { at: Date.now(), docs };
  return docs;
}

// Khối kiến thức cốt lõi cho prompt. topic 'villa'/'phuDinh': chỉ dự án đó; 'both': tất cả.
export async function ssotBlock(topic: 'villa' | 'phuDinh' | 'both'): Promise<{ text: string; projects: Set<SsotProject> }> {
  const docs = (await loadSsotDocs()).filter(d => topic === 'both' || d.project === topic || d.project === 'other');
  if (!docs.length) return { text: '', projects: new Set() };
  const name = (p: SsotProject) => (p === 'villa' ? "Villa Ny'ah" : p === 'phuDinh' ? "Ny'ah Phú Định" : 'Nhã Đạt');
  const body = docs.map(d => `--- DỰ ÁN: ${name(d.project)} ---\n${d.text}`).join('\n\n');
  return {
    text: `\n\n=== KIẾN THỨC CỐT LÕI (nguồn SSOT, MỚI NHẤT - khi mâu thuẫn với "dữ liệu liên quan" bên dưới thì phần này thắng) ===\n${body}`,
    projects: new Set(docs.map(d => d.project)),
  };
}

// Đoạn RAG lấy từ chính file SSOT (đã có nguyên văn ở khối trên) -> bỏ cho khỏi lặp.
export function isSsotChunk(chunkText: string): boolean {
  return (chunkText.split('\n')[0] || '').includes(PREFIX);
}
