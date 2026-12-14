/* ======================================================================
   PROJE   : NovaStore E-Ticaret Veri Yönetim Sistemi
   HAZIRLAYAN : Erencan Yılmaz
   VERİTABANI : Microsoft SQL Server (T-SQL)
   NOT     : Script baştan sona tek seferde çalıştırılabilir (F5).
   ====================================================================== */


/* ======================================================================
   BÖLÜM 1: VERİ TABANI TASARIMI (DDL)
   ====================================================================== */

-- BÖLÜM 1 / Adım 1: Veri tabanı oluşturma (NovaStoreDB)
-- Script tekrar çalıştırılırsa eski veri tabanı silinip baştan kurulur.
USE master;
GO

IF DB_ID('NovaStoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE NovaStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaStoreDB;
END
GO

CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

-- BÖLÜM 1 / Adım 2-A: Categories tablosu
CREATE TABLE Categories (
    CategoryID   INT IDENTITY(1,1) NOT NULL,
    CategoryName VARCHAR(50)       NOT NULL,
    CONSTRAINT PK_Categories PRIMARY KEY (CategoryID)
);
GO

-- BÖLÜM 1 / Adım 2-C: Customers tablosu (Orders'dan önce oluşturulmalı)
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) NOT NULL,
    FullName   VARCHAR(50),
    City       VARCHAR(20),
    Email      VARCHAR(100),
    CONSTRAINT PK_Customers PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email)          -- E-posta benzersiz
);
GO

-- BÖLÜM 1 / Adım 2-B: Products tablosu (Categories'e bağlı)
CREATE TABLE Products (
    ProductID   INT IDENTITY(1,1) NOT NULL,
    ProductName VARCHAR(100)      NOT NULL,
    Price       DECIMAL(10,2),
    Stock       INT               CONSTRAINT DF_Products_Stock DEFAULT 0,   -- Varsayılan stok 0
    CategoryID  INT,
    CONSTRAINT PK_Products PRIMARY KEY (ProductID),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID)
        REFERENCES Categories (CategoryID)
);
GO

-- BÖLÜM 1 / Adım 2-D: Orders tablosu (Customers'a bağlı)
CREATE TABLE Orders (
    OrderID     INT IDENTITY(1,1) NOT NULL,
    CustomerID  INT,
    OrderDate   DATETIME          CONSTRAINT DF_Orders_OrderDate DEFAULT GETDATE(),  -- Varsayılan: şimdiki zaman
    TotalAmount DECIMAL(10,2),
    CONSTRAINT PK_Orders PRIMARY KEY (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers (CustomerID)
);
GO

-- BÖLÜM 1 / Adım 2-E: OrderDetails tablosu (ara tablo: Orders - Products)
CREATE TABLE OrderDetails (
    DetailID  INT IDENTITY(1,1) NOT NULL,
    OrderID   INT,
    ProductID INT,
    Quantity  INT,
    CONSTRAINT PK_OrderDetails PRIMARY KEY (DetailID),
    CONSTRAINT FK_OrderDetails_Orders   FOREIGN KEY (OrderID)   REFERENCES Orders (OrderID),
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID) REFERENCES Products (ProductID)
);
GO


/* ======================================================================
   BÖLÜM 2: VERİ GİRİŞİ (DML - INSERT)
   ====================================================================== */

-- BÖLÜM 2 / Görev 1: 5 adet kategori (ID'ler 1-5 olarak oluşur)
INSERT INTO Categories (CategoryName) VALUES
(N'Elektronik'),     -- 1
(N'Giyim'),          -- 2
(N'Kitap'),          -- 3
(N'Kozmetik'),       -- 4
(N'Ev ve Yaşam');    -- 5
GO

-- BÖLÜM 2 / Görev 2: 12 adet ürün (her kategoride en az 2 ürün)
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
(N'Kablosuz Kulaklık',                 1299.90,  45, 1),   -- ProductID 1
(N'Akıllı Saat',                       2499.00,  12, 1),   -- 2
(N'Powerbank 20000 mAh',                649.50,  80, 1),   -- 3
(N'Basic Tişört',                       249.90, 150, 2),   -- 4
(N'Kot Pantolon',                       799.00,  18, 2),   -- 5
(N'Kışlık Mont',                       1899.00,   9, 2),   -- 6
(N'Veri Tabanı Yönetim Sistemleri',     320.00,  60, 3),   -- 7
(N'SQL ile Veri Analizi',               275.50,  25, 3),   -- 8
(N'Nemlendirici Krem',                  189.90,  90, 4),   -- 9
(N'Parfüm 50 ml',                       950.00,   7, 4),   -- 10
(N'French Press Kahve Demliği',         349.90,  33, 5),   -- 11
(N'LED Masa Lambası',                   459.00,   5, 5);   -- 12
GO

-- BÖLÜM 2 / Görev 3: 6 adet müşteri (CustomerID 1-6)
INSERT INTO Customers (FullName, City, Email) VALUES
(N'Ahmet Yılmaz', N'Eskişehir', 'ahmet.yilmaz@novamail.com'),   -- 1
(N'Zeynep Kaya',  N'Ankara',    'zeynep.kaya@novamail.com'),    -- 2
(N'Mehmet Demir', N'İstanbul',  'mehmet.demir@novamail.com'),   -- 3
(N'Elif Şahin',   N'İzmir',     'elif.sahin@novamail.com'),     -- 4
(N'Can Arslan',   N'Eskişehir', 'can.arslan@novamail.com'),     -- 5
(N'Ayşe Çelik',   N'Bursa',     'ayse.celik@novamail.com');     -- 6
GO

-- BÖLÜM 2 / Görev 4a: 10 adet sipariş (farklı tarihlerde)
-- TotalAmount değerleri, aşağıdaki sipariş detaylarındaki (fiyat x adet) toplamlarıyla eşleşir.
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2026-09-05T10:15:00', 1799.70),   -- OrderID 1
(2, '2026-09-18T14:40:00',  595.50),   -- 2
(3, '2026-10-02T09:05:00', 3148.50),   -- 3
(1, '2026-10-14T18:20:00',  729.70),   -- 4
(4, '2026-10-21T11:30:00', 2698.00),   -- 5
(5, '2026-11-03T16:45:00', 1139.90),   -- 6
(2, '2026-11-11T20:10:00', 1758.00),   -- 7
(6, '2026-11-19T13:00:00', 1548.70),   -- 8
(3, '2026-11-27T21:25:00',  915.50),   -- 9
(1, '2026-12-02T12:50:00', 1949.40);   -- 10
GO

-- BÖLÜM 2 / Görev 4b: Sipariş detayları (OrderID, ProductID, Quantity)
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
(1, 1, 1), (1, 4, 2),      -- Sipariş 1: Kulaklık + 2 Tişört
(2, 7, 1), (2, 8, 1),      -- Sipariş 2: 2 kitap
(3, 2, 1), (3, 3, 1),      -- Sipariş 3: Akıllı Saat + Powerbank
(4, 9, 2), (4, 11, 1),     -- Sipariş 4: 2 Krem + French Press
(5, 6, 1), (5, 5, 1),      -- Sipariş 5: Mont + Kot Pantolon
(6, 10, 1), (6, 9, 1),     -- Sipariş 6: Parfüm + Krem
(7, 3, 2), (7, 12, 1),     -- Sipariş 7: 2 Powerbank + Masa Lambası
(8, 4, 3), (8, 5, 1),      -- Sipariş 8: 3 Tişört + Kot Pantolon
(9, 7, 2), (9, 8, 1),      -- Sipariş 9: 2 VTYS kitabı + SQL kitabı
(10, 1, 1), (10, 3, 1);    -- Sipariş 10: Kulaklık + Powerbank
GO

-- (Kontrol sorgusu) Verilerin yüklendiğini görmek için:
SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Customers;
SELECT * FROM Orders;
SELECT * FROM OrderDetails;
GO


/* ======================================================================
   BÖLÜM 3: SORGULAMA VE ANALİZ (DQL - SELECT ve JOINS)
   ====================================================================== */

-- BÖLÜM 3 / Soru 1: Stoğu 20'den az olan ürünler (stoğa göre AZALAN sırada)
SELECT ProductName AS [Ürün Adı],
       Stock       AS [Stok]
FROM   Products
WHERE  Stock < 20
ORDER BY Stock DESC;
GO

-- BÖLÜM 3 / Soru 2: Hangi müşteri, hangi tarihte sipariş vermiş? (INNER JOIN)
SELECT c.FullName    AS [Müşteri Adı],
       c.City        AS [Şehir],
       o.OrderDate   AS [Sipariş Tarihi],
       o.TotalAmount AS [Toplam Tutar]
FROM   Customers c
INNER JOIN Orders o ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate;
GO

-- BÖLÜM 3 / Soru 3: "Ahmet Yılmaz" isimli müşterinin aldığı ürünler, fiyatları ve kategorileri
-- (Customers -> Orders -> OrderDetails -> Products -> Categories zincirleme JOIN)
SELECT c.FullName     AS [Müşteri],
       p.ProductName  AS [Ürün Adı],
       p.Price        AS [Fiyat],
       cat.CategoryName AS [Kategori]
FROM   Customers c
INNER JOIN Orders       o   ON o.CustomerID  = c.CustomerID
INNER JOIN OrderDetails od  ON od.OrderID    = o.OrderID
INNER JOIN Products     p   ON p.ProductID   = od.ProductID
INNER JOIN Categories   cat ON cat.CategoryID = p.CategoryID
WHERE  c.FullName = N'Ahmet Yılmaz';
GO

-- BÖLÜM 3 / Soru 4: Hangi kategoride toplam kaç ürün var? (LEFT JOIN + GROUP BY + COUNT)
-- LEFT JOIN sayesinde hiç ürünü olmayan kategori de 0 ile listelenir.
SELECT cat.CategoryName    AS [Kategori],
       COUNT(p.ProductID)  AS [Ürün Sayısı]
FROM   Categories cat
LEFT JOIN Products p ON p.CategoryID = cat.CategoryID
GROUP BY cat.CategoryName
ORDER BY [Ürün Sayısı] DESC;
GO

-- BÖLÜM 3 / Soru 5: Müşteri bazlı toplam ciro (en çok harcayandan en aza doğru)
SELECT c.FullName          AS [Müşteri],
       SUM(o.TotalAmount)  AS [Toplam Ciro]
FROM   Customers c
INNER JOIN Orders o ON o.CustomerID = c.CustomerID
GROUP BY c.FullName
ORDER BY [Toplam Ciro] DESC;
GO

-- BÖLÜM 3 / Soru 6: Bugünün tarihine göre siparişlerin üzerinden kaç gün geçmiş? (DATEDIFF + GETDATE)
SELECT o.OrderID                              AS [Sipariş No],
       o.OrderDate                            AS [Sipariş Tarihi],
       DATEDIFF(DAY, o.OrderDate, GETDATE())  AS [Geçen Gün]
FROM   Orders o
ORDER BY o.OrderDate;
GO


/* ======================================================================
   BÖLÜM 4: İLERİ SEVİYE VERİ TABANI NESNELERİ
   ====================================================================== */

-- BÖLÜM 4 / Görev 1: vw_SiparisOzet view'ı
-- (Müşteri Adı, Sipariş Tarihi, Ürün Adı ve Adet bilgileri tek tablo gibi)
-- Not: CREATE VIEW, batch'in ilk komutu olmalıdır; bu yüzden öncesinde GO var.
CREATE VIEW vw_SiparisOzet
AS
SELECT c.FullName     AS MusteriAdi,
       o.OrderDate    AS SiparisTarihi,
       p.ProductName  AS UrunAdi,
       od.Quantity    AS Adet
FROM   Customers c
INNER JOIN Orders       o  ON o.CustomerID = c.CustomerID
INNER JOIN OrderDetails od ON od.OrderID   = o.OrderID
INNER JOIN Products     p  ON p.ProductID  = od.ProductID;
GO

-- View'ın kullanımı:
SELECT * FROM vw_SiparisOzet ORDER BY SiparisTarihi;
GO

-- BÖLÜM 4 / Görev 2: Yedekleme (BACKUP DATABASE)
-- Not: C:\Yedek\ klasörü bilgisayarda önceden oluşturulmuş olmalıdır.
USE master;
GO

BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH FORMAT, INIT,
     NAME = 'NovaStoreDB Tam Yedek',
     STATS = 10;
GO
