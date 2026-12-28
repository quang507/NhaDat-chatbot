// Bỏ dấu gạch dài (— và –) khỏi câu trả lời: người thật nhắn tin không gõ dấu này,
// nó làm câu trả lời lộ giọng máy. Mô hình vẫn hay viết dù persona đã cấm, nên lọc ở
// đây cho chắc. Câu trả lời đi theo từng mẩu (stream) nên phải nhớ khoảng trắng cuối
// mẩu trước: " —" và " chữ" có thể nằm ở hai mẩu khác nhau.

function clean(text: string): string {
  return text
    .replace(/(\d)\s*[—–]\s*(?=\d)/g, '$1-')   // khoảng số: 40–50 -> 40-50
    .replace(/[ \t]*—[ \t]*/g, ', ')            // gạch dài giữa câu -> dấu phẩy
    .replace(/[ \t]+–[ \t]+/g, ', ')            // gạch vừa có khoảng trắng hai bên -> dấu phẩy
    .replace(/–/g, '-')                          // gạch vừa còn lại -> gạch nối
    .replace(/,[ \t]*,/g, ',')
    .replace(/\n, /g, '\n');                  // không mở dòng bằng dấu phẩy
}

/** Trả về hàm lọc cho MỘT câu trả lời; gọi lần lượt với từng mẩu của stream. */
export function createDashCleaner(): (piece: string) => string {
  let held = '';
  return (piece: string) => {
    const text = held + piece;
    // Giữ lại phần đuôi còn có thể ghép với mẩu sau (khoảng trắng, gạch, chữ số trước gạch).
    const m = text.match(/(\d?[ \t]*[—–]?[ \t]*)$/);
    const cut = m && m[1] ? text.length - m[1].length : text.length;
    held = text.slice(cut);
    return clean(text.slice(0, cut));
  };
}

/** Lọc một chuỗi trọn vẹn (không stream). */
export function stripLongDashes(text: string): string {
  return clean(text);
}
