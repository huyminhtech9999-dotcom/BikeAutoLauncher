# BikeAutoLauncher
Bản Tiếng Việt — Thuyết trình đơn giản hóa (BikeAutoLauncher v3.4.0)

1. Đây là dự án gì?

  BikeAutoLauncher v3.4.0 là màn hình điều khiển (launcher) dành cho xe máy chạy trên các điện thoại Android cũ hoặc cấu hình thấp (RAM ít, chip phổ thông, bộ nhớ chậm — thử nghiệm thực tế trên Vivo Y11 RAM 3GB, Android 11). Thay vì phải bấm qua lại nhiều ứng dụng, người lái có 1 màn hình gọn gàng, dễ nhìn, ít giật lag.

2. Vì sao cần làm?
   
  Các máy cấu hình không đủ mạnh dễ đầy RAM, giật lag hoặc nóng máy khi vừa mở bản đồ dẫn đường vừa phát nhạc/video.
  Giao diện gốc của hãng thường kèm nhiều dịch vụ chạy ngầm không cần thiết lúc chạy xe.
  Các bản Android mới (như Android 11) hạn chế một số nút bật/tắt nhanh, nên cần cơ chế điều khiển riêng.
  
  3. Người dùng được lợi gì?

  Tận dụng lại máy cũ, chạy mượt hơn: Giảm tải RAM và CPU để ưu tiên cho bản đồ và tác vụ chính.
  Nhìn 1 biết ngay: Bố cục 2 cột trực quan — bên trái là Bản đồ / YouTube / TikTok, bên phải là Pin, Nhiệt độ, RAM và các nút bật/tắt nhanh.
  Cài đặt & quay lại dễ: Cài qua Wi-Fi bằng script tự động, có chế độ chạy thử (Dry-Run) và 1 lệnh khôi phục về giao diện gốc bất cứ lúc nào.
  
  4. Nó hoạt động ra sao?
  (Hiểu đơn giản)Dùng chung 1 khung web cho các tab Bản đồ/YouTube/TikTok thay vì mở nhiều tiến trình nặng; đổi tab xong sẽ tự dọn bớt lịch sử/bộ nhớ đệm.
  Chế độ siêu nhẹ (Ultra-Low RAM): Tắt hiệu ứng chuyển cảnh rườm rà, giãn chu kỳ kiểm tra thông số máy khi đang phát video, và hạ chất lượng mặc định về mức vừa đủ (≤ 480p khi bật chế độ này).
  Nút Dọn RAM thông minh: Giải phóng các tiến trình nền dư thừa nhưng vẫn giữ an toàn cho những ứng dụng quan trọng (bản đồ, dẫn đường, Shizuku, hình nền).

5. So sánh nhanh

  Điểm nhìn          BikeAutoLauncher           Màn hình gốc trên máy yếu      Android Auto / App xe
  Máy cấu hình thấp  Tối ưu riêng cho RAM ít    Dễ nặng máy, tràn RAM          Thường yêu cầu cấu hình/đầu xe cao
  Thao tác khi lái   Gọn trên 1 màn hình        Phải mở nhiều menu             Phụ thuộc chuẩn xe
  Quay về như cũ     1 lệnh khôi phục           Mặc định                       Khó can thiệp
  
6. Chốt lại trước khi dùng
Cấp quyền cần thiết → Cho phép chạy nền/tự khởi chạy → Bật Shizuku 
