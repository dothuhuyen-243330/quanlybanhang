/* =====================================================================
   FILE 1/3: TẠO LẬP CẤU TRÚC CSDL — PHẦN 5 (JOKAuthenticDB)
   Phạm vi: Mục V (Kết quả dự kiến) & Mục VI (Đặc tả Use Case: 10 nhóm
            chức năng — Tài khoản, Nhân viên, Khách hàng, Sản phẩm,
            Đơn hàng, Kho hàng, Thanh toán, Tài chính, Báo cáo, Lịch sử)
   ===================================================================== */

IF DB_ID(N'JOKAuthenticDB') IS NULL
    CREATE DATABASE JOKAuthenticDB;
GO

USE JOKAuthenticDB;
GO

IF OBJECT_ID(N'dbo.VaiTro', N'U') IS NULL
CREATE TABLE VaiTro (
    VaiTroID INT IDENTITY(1,1) PRIMARY KEY,
    TenVaiTro NVARCHAR(50) NOT NULL
);
GO

IF OBJECT_ID(N'dbo.NhanVien', N'U') IS NULL
CREATE TABLE NhanVien (
    NhanVienID INT IDENTITY(1,1) PRIMARY KEY,
    VaiTroID INT NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15),
    Email VARCHAR(100),
    TenDangNhap VARCHAR(50) UNIQUE NOT NULL,
    MatKhau VARCHAR(255) NOT NULL,
    TrangThai NVARCHAR(30) DEFAULT N'Đang hoạt động',
    FOREIGN KEY (VaiTroID) REFERENCES VaiTro(VaiTroID)
);
GO

IF OBJECT_ID(N'dbo.KhachHang', N'U') IS NULL
CREATE TABLE KhachHang (
    KhachHangID INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100),
    DiaChi NVARCHAR(255)
);
GO

IF OBJECT_ID(N'dbo.NhaCungCap', N'U') IS NULL
CREATE TABLE NhaCungCap (
    NhaCungCapID INT IDENTITY(1,1) PRIMARY KEY,
    TenNhaCungCap NVARCHAR(150) NOT NULL,
    SoDienThoai VARCHAR(15),
    Email VARCHAR(100),
    DiaChi NVARCHAR(255)
);
GO

IF OBJECT_ID(N'dbo.DanhMuc', N'U') IS NULL
CREATE TABLE DanhMuc (
    DanhMucID INT IDENTITY(1,1) PRIMARY KEY,
    TenDanhMuc NVARCHAR(100) NOT NULL
);
GO

IF OBJECT_ID(N'dbo.SanPham', N'U') IS NULL
CREATE TABLE SanPham (
    SanPhamID INT IDENTITY(1,1) PRIMARY KEY,
    DanhMucID INT NOT NULL,
    NhaCungCapID INT,
    MaSanPham VARCHAR(30) UNIQUE NOT NULL,
    TenSanPham NVARCHAR(150) NOT NULL,
    ThuongHieu NVARCHAR(100),
    GiaNhap DECIMAL(18,2),
    GiaBan DECIMAL(18,2) NOT NULL,
    MauSac NVARCHAR(50),
    KichThuoc NVARCHAR(50),
    TrangThai NVARCHAR(30),
    FOREIGN KEY (DanhMucID) REFERENCES DanhMuc(DanhMucID),
    FOREIGN KEY (NhaCungCapID) REFERENCES NhaCungCap(NhaCungCapID)
);
GO

IF OBJECT_ID(N'dbo.DonHang', N'U') IS NULL
CREATE TABLE DonHang (
    DonHangID INT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang VARCHAR(30) UNIQUE NOT NULL,
    KhachHangID INT NOT NULL,
    NhanVienID INT NOT NULL,
    NgayDat DATETIME DEFAULT GETDATE(),
    NgayDuKienHangVe DATE,
    TrangThai NVARCHAR(40),
    TongTien DECIMAL(18,2) DEFAULT 0,
    TienCoc DECIMAL(18,2) DEFAULT 0,
    DaThanhToan DECIMAL(18,2) DEFAULT 0,
    FOREIGN KEY (KhachHangID) REFERENCES KhachHang(KhachHangID),
    FOREIGN KEY (NhanVienID) REFERENCES NhanVien(NhanVienID)
);
GO

IF OBJECT_ID(N'dbo.ChiTietDonHang', N'U') IS NULL
CREATE TABLE ChiTietDonHang (
    ChiTietID INT IDENTITY(1,1) PRIMARY KEY,
    DonHangID INT NOT NULL,
    SanPhamID INT NOT NULL,
    SoLuong INT NOT NULL,
    DonGia DECIMAL(18,2) NOT NULL,
    ThanhTien DECIMAL(18,2),
    FOREIGN KEY (DonHangID) REFERENCES DonHang(DonHangID),
    FOREIGN KEY (SanPhamID) REFERENCES SanPham(SanPhamID)
);
GO

IF OBJECT_ID(N'dbo.ThanhToan', N'U') IS NULL
CREATE TABLE ThanhToan (
    ThanhToanID INT IDENTITY(1,1) PRIMARY KEY,
    DonHangID INT NOT NULL,
    NhanVienID INT NOT NULL,
    NgayThanhToan DATETIME DEFAULT GETDATE(),
    SoTien DECIMAL(18,2) NOT NULL,
    LoaiThanhToan NVARCHAR(30),
    PhuongThuc NVARCHAR(30),
    FOREIGN KEY (DonHangID) REFERENCES DonHang(DonHangID),
    FOREIGN KEY (NhanVienID) REFERENCES NhanVien(NhanVienID)
);
GO

IF OBJECT_ID(N'dbo.ChiPhi', N'U') IS NULL
CREATE TABLE ChiPhi (
    ChiPhiID INT IDENTITY(1,1) PRIMARY KEY,
    DonHangID INT,
    LoaiChiPhi NVARCHAR(100),
    SoTien DECIMAL(18,2),
    NgayChi DATE DEFAULT GETDATE(),
    FOREIGN KEY (DonHangID) REFERENCES DonHang(DonHangID)
);
GO

IF OBJECT_ID(N'dbo.DonDatNCC', N'U') IS NULL
CREATE TABLE DonDatNCC (
    DonDatNCCID INT IDENTITY(1,1) PRIMARY KEY,
    DonHangID INT NOT NULL,
    NhaCungCapID INT NOT NULL,
    NgayDat DATETIME DEFAULT GETDATE(),
    NgayDuKien DATE,
    TrangThai NVARCHAR(40),
    FOREIGN KEY (DonHangID) REFERENCES DonHang(DonHangID),
    FOREIGN KEY (NhaCungCapID) REFERENCES NhaCungCap(NhaCungCapID)
);
GO

IF OBJECT_ID(N'dbo.LichSuThaoTac', N'U') IS NULL
CREATE TABLE LichSuThaoTac (
    LichSuID INT IDENTITY(1,1) PRIMARY KEY,
    NhanVienID INT,
    BangTacDong NVARCHAR(100),
    HanhDong NVARCHAR(30),
    NoiDung NVARCHAR(500),
    ThoiGian DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (NhanVienID) REFERENCES NhanVien(NhanVienID)
);
GO

PRINT N'Đã tạo cấu trúc CSDL Phần 5 (JOKAuthenticDB) thành công.';
GO
