-- 1. Giải pháp kiến trúc (công cụ dùng)

* WHERE: lọc dữ liệu
* AND / OR: kết hợp điều kiện
* (): gom nhóm logic, tránh sai thứ tự ưu tiên
* CASE WHEN: tạo cột ảo Alert_Level
* ORDER BY: sắp xếp
* LIMIT + OFFSET: phân trang

-- 2. Tư duy xử lý

* Input: bảng Orders (total_amount, status, note, user_id)

* Output:

  * Dữ liệu đơn hàng
  * Cột Alert_Level

* Điều kiện:

  * total_amount từ 2.000.000 đến 5.000.000
  * status != 'CANCELLED'
  * (note LIKE '%gấp%' OR user_id IS NULL)

* Hiển thị:

  * > 4.000.000 → 'Nguy hiểm'
  * còn lại → 'Bình thường'

* Phân trang:

  * Page 3, limit 20 → OFFSET = (3 - 1) * 20 = 40


-- 3. Mổ xẻ bẫy OR

Sai:

WHERE A AND B AND C OR D

SQL hiểu là:

(A AND B AND C) OR D

→ chỉ cần D đúng là lọt hết, phá điều kiện A, B

Cách sửa:

AND (C OR D)

→ dùng ngoặc để khóa logic


-- 4. Chống bẫy đầu vào (Backend)

OFFSET = (page - 1) * limit

Chặn page lỗi:

if page is None or page < 1:
page = 1

offset = (page - 1) * 20

---

-- 5. Code SQL

SELECT
*,
CASE
WHEN total_amount > 4000000 THEN 'Nguy hiểm'
ELSE 'Bình thường'
END AS Alert_Level
FROM Orders
WHERE
total_amount BETWEEN 2000000 AND 5000000
AND status != 'CANCELLED'
AND (
note LIKE '%gấp%'
OR user_id IS NULL
)
ORDER BY total_amount DESC
LIMIT 20 OFFSET 40;
