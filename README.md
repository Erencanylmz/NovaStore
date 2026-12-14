# NovaStore – E-Ticaret Veri Yönetim Sistemi

NovaStore adlı hayali bir e-ticaret şirketi için **Microsoft SQL Server (T-SQL)** ile hazırlanmış ilişkisel veritabanı projesi. Veritabanı tasarımı, örnek veri girişi, JOIN'li analiz sorguları, view ve yedekleme adımlarını tek bir script içinde içerir.

**Hazırlayan:** Erencan Yılmaz

---

## Teknolojiler

- Microsoft SQL Server
- T-SQL
- SQL Server Management Studio (SSMS)

## Veritabanı Yapısı

| Tablo | Açıklama | İlişki |
|---|---|---|
| `Categories` | Ürün kategorileri | — |
| `Products` | Ürünler (fiyat, stok) | `CategoryID` → Categories |
| `Customers` | Müşteriler (e-posta benzersiz) | — |
| `Orders` | Siparişler (tarih, toplam tutar) | `CustomerID` → Customers |
| `OrderDetails` | Sipariş–ürün ara tablosu (adet) | `OrderID` → Orders, `ProductID` → Products |

```
Categories 1 ──< Products 1 ──< OrderDetails >── 1 Orders >── 1 Customers
```

**Kısıtlar:**
- Tüm tablolarda `IDENTITY` ile otomatik artan birincil anahtar
- `Customers.Email` → `UNIQUE`
- `Products.Stock` → varsayılan değer `0`
- `Orders.OrderDate` → varsayılan değer `GETDATE()`

## Örnek Veri

- 5 kategori (Elektronik, Giyim, Kitap, Kozmetik, Ev ve Yaşam)
- 12 ürün (her kategoride en az 2)
- 6 müşteri
- 10 sipariş ve 20 sipariş detayı

Siparişlerdeki `TotalAmount` değerleri, sipariş detaylarındaki **fiyat × adet** toplamlarıyla birebir eşleşir.

## Analiz Sorguları

| # | Soru | Kullanılan yapı |
|---|---|---|
| 1 | Stoğu 20'den az olan ürünler | `WHERE`, `ORDER BY DESC` |
| 2 | Hangi müşteri hangi tarihte sipariş vermiş | `INNER JOIN` |
| 3 | "Ahmet Yılmaz"ın aldığı ürünler, fiyatları ve kategorileri | 5 tabloluk zincirleme `JOIN` |
| 4 | Her kategorideki ürün sayısı | `LEFT JOIN`, `GROUP BY`, `COUNT` |
| 5 | Müşteri bazlı toplam ciro | `GROUP BY`, `SUM` |
| 6 | Siparişlerin üzerinden geçen gün sayısı | `DATEDIFF`, `GETDATE` |

## İleri Seviye Nesneler

- **`vw_SiparisOzet` (View):** Müşteri adı, sipariş tarihi, ürün adı ve adet bilgisini tek tablo gibi sunar.
  ```sql
  SELECT * FROM vw_SiparisOzet ORDER BY SiparisTarihi;
  ```
- **Yedekleme:** `BACKUP DATABASE` ile `C:\Yedek\NovaStoreDB.bak` dosyasına tam yedek alınır.

## Nasıl Çalıştırılır

1. `C:\Yedek\` klasörünü oluşturun (yedekleme adımı için gerekli).
2. `NovaStore.sql` dosyasını SSMS'te açın.
3. **F5** ile tüm script'i çalıştırın.

Script tekrar çalıştırılabilir: `NovaStoreDB` zaten varsa silinip baştan kurulur.

> Veritabanı `Turkish_CI_AS` collation'ı ile oluşturulur; böylece Türkçe karakterler (ş, ı, ğ, İ) doğru saklanır.

## Dosyalar

```
├── NovaStore.sql      # Tüm script (DDL, DML, sorgular, view, yedekleme)
├── README.md
└── screenshots/       # Sorgu sonuçlarının ekran görüntüleri
```
