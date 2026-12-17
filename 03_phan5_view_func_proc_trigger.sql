/* =====================================================================
   FILE 3/3: VIEW, FUNCTION, STORED PROCEDURE & TRIGGER — PHẦN 5
   CSDL: JOKAuthenticDB (SQL Server / T-SQL)
   ===================================================================== */

USE JOKAuthenticDB;
GO

/* 1. VIEW: Tổng hợp doanh thu, tiền cọc, chi phí & lợi nhuận dự kiến */
CREATE OR ALTER VIEW vw_BaoCaoHieuQuaPhan5
AS
SELECT
    dh.DonHangID,
    dh.MaDonHang,
    dh.TrangThai,
    dh.TongTien AS DoanhThu,
    dh.TienCoc,
    dh.DaThanhToan,
    (dh.TongTien - dh.DaThanhToan) AS ConPhaiThu,
    COALESCE(cp.TongChiPhi, 0) AS TongChiPhi,
    dh.TongTien - COALESCE(cp.TongChiPhi, 0) AS LoiNhuanDuKien
FROM DonHang dh
LEFT JOIN (
    SELECT DonHangID, SUM(SoTien) AS TongChiPhi
    FROM ChiPhi
    GROUP BY DonHangID
) cp ON dh.DonHangID = cp.DonHangID;
GO

/* 2. FUNCTION: Tính lợi nhuận ròng dự kiến của một đơn hàng */
CREATE OR ALTER FUNCTION fn_TinhLoiNhuanDonPhan5
(
    @DonHangID INT
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @DoanhThu DECIMAL(18,2) = 0;
    DECLARE @ChiPhi DECIMAL(18,2) = 0;

    SELECT @DoanhThu = COALESCE(TongTien, 0)
    FROM DonHang
    WHERE DonHangID = @DonHangID;

    SELECT @ChiPhi = COALESCE(SUM(SoTien), 0)
    FROM ChiPhi
    WHERE DonHangID = @DonHangID;

    RETURN @DoanhThu - @ChiPhi;
END;
GO

/* 3. STORED PROCEDURE: Phê duyệt chỉnh sửa trạng thái đơn & ghi lịch sử */
CREATE OR ALTER PROCEDURE sp_PheDuyetCapNhatDonPhan5
    @NhanVienQuanLyID INT,
    @DonHangID INT,
    @TrangThaiMoi NVARCHAR(40)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TrangThaiCu NVARCHAR(40);
    SELECT @TrangThaiCu = TrangThai FROM DonHang WHERE DonHangID = @DonHangID;

    UPDATE DonHang
    SET TrangThai = @TrangThaiMoi
    WHERE DonHangID = @DonHangID;

    INSERT INTO LichSuThaoTac (NhanVienID, BangTacDong, HanhDong, NoiDung)
    VALUES (
        @NhanVienQuanLyID,
        N'DonHang',
        N'PHÊ DUYỆT',
        CONCAT(N'Đơn ID=', @DonHangID, N': ', @TrangThaiCu, N' -> ', @TrangThaiMoi)
    );
END;
GO

/* 4. TRIGGER: Tự động ghi nhật ký khi phát sinh giao dịch thanh toán */
CREATE OR ALTER TRIGGER trg_GhiLogThanhToanPhan5
ON ThanhToan
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO LichSuThaoTac (NhanVienID, BangTacDong, HanhDong, NoiDung)
    SELECT
        i.NhanVienID,
        N'ThanhToan',
        N'THÊM MỚI',
        CONCAT(N'Thu ', i.SoTien, N' (', i.LoaiThanhToan, N') cho DonHangID=', i.DonHangID)
    FROM inserted i;
END;
GO

PRINT N'Đã tạo View, Function, Stored Procedure và Trigger Phần 5 thành công.';
GO
