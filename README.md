# 🛒 Sales Analytics — SQL Server (Docker) + Python + ML

> Phân tích dữ liệu bán hàng từ SQL Server chạy trong Docker, trực quan hóa bằng Matplotlib/Plotly và dự đoán bằng Machine Learning.

---

## 📁 Cấu Trúc Thư Mục

```
sql-sales-project/
├── docker-compose.yml          # Khởi động SQL Server 2022 trong Docker
├── init_database.sql           # Tạo CSDL, bảng và dữ liệu mẫu
├── requirements.txt            # Thư viện Python cần cài
├── notebooks/
│   └── sales_analysis.ipynb   # ★ Notebook chính: phân tích + ML
├── screenshots/                # Biểu đồ xuất ra (tạo tự động)
└── README.md
```

---

## 🗃️ Sơ Đồ CSDL (ERD)

```
Categories ──< Products ──< OrderItems >── Orders >── Customers
   CategoryID      ProductID    ItemID        OrderID    CustomerID
   CategoryName    ProductName  OrderID       CustomerID FullName
   Description     CategoryID   ProductID     OrderDate  Email
                   Price        Quantity      TotalAmount City
                   Stock        UnitPrice     Status
                   CreatedAt                  PaymentMethod
```

**Quan hệ:**
- 1 `Category` có nhiều `Products`
- 1 `Order` có nhiều `OrderItems`
- 1 `Customer` có nhiều `Orders`
- 1 `Product` xuất hiện trong nhiều `OrderItems`

---

## ⚡ Hướng Dẫn Chạy Từng Bước

### Bước 1 — Cài đặt yêu cầu

```bash
# Cần có Docker Desktop đang chạy
docker --version          # Kiểm tra Docker
python --version          # Cần Python 3.9+

# Cài ODBC Driver cho SQL Server (Ubuntu/Debian)
curl https://packages.microsoft.com/keys/microsoft.asc | sudo apt-key add -
curl https://packages.microsoft.com/config/ubuntu/22.04/prod.list \
  | sudo tee /etc/apt/sources.list.d/mssql-release.list
sudo apt-get update
sudo ACCEPT_EULA=Y apt-get install -y msodbcsql18

# Cài ODBC Driver (macOS)
brew tap microsoft/mssql-release https://github.com/Microsoft/homebrew-mssql-release
brew install msodbcsql18

# Cài ODBC Driver (Windows)
# Tải từ: https://aka.ms/downloadmsodbcsql
```

### Bước 2 — Khởi động SQL Server bằng Docker

```bash
# Clone hoặc cd vào thư mục dự án
cd sql-sales-project

# Khởi động container SQL Server (chạy nền)
docker-compose up -d

# Kiểm tra container đã chạy chưa
docker ps
# Kết quả mong đợi: sqlserver_sales ... Up ... 0.0.0.0:1433->1433/tcp

# Xem logs nếu cần debug
docker logs sqlserver_sales

# Chờ SQL Server sẵn sàng (~30-60 giây), kiểm tra health
docker inspect sqlserver_sales | grep Health
```

> 💡 **Giải thích docker-compose.yml:**
> - `image`: dùng SQL Server 2022 từ Microsoft Container Registry
> - `SA_PASSWORD`: mật khẩu tài khoản system admin (phải đủ mạnh: chữ hoa, số, ký tự đặc biệt)
> - `ports: "1433:1433"`: map cổng container ra máy host để Python kết nối
> - `volumes`: lưu dữ liệu vào volume của Docker, không mất khi restart container

### Bước 3 — Tạo CSDL và dữ liệu mẫu

```bash
# Cách 1: Dùng sqlcmd trong container
docker exec -it sqlserver_sales \
  /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P 'StrongPass123!' \
  -i /dev/stdin -No \
  < init_database.sql

# Cách 2: Kết nối bằng Azure Data Studio (GUI)
# Server: localhost,1433  |  User: sa  |  Password: StrongPass123!

# Cách 3: Dùng DBeaver, TablePlus, HeidiSQL...
```

> 💡 **File init_database.sql tạo:**
> - 5 bảng: Categories, Products, Customers, Orders, OrderItems
> - 5 danh mục, 17 sản phẩm công nghệ
> - 30 khách hàng tại 5 thành phố VN
> - 80 đơn hàng ngẫu nhiên trong 365 ngày qua

### Bước 4 — Cài đặt thư viện Python

```bash
# Tạo virtual environment (khuyến nghị)
python -m venv venv
source venv/bin/activate     # Linux/macOS
# venv\Scripts\activate      # Windows

# Cài thư viện
pip install -r requirements.txt
```

> 💡 **Thư viện chính:**
> | Thư viện | Mục đích |
> |---|---|
> | `pyodbc` | Kết nối SQL Server qua ODBC |
> | `sqlalchemy` | Engine database cho pandas |
> | `pandas` | Thao tác bảng dữ liệu |
> | `matplotlib / seaborn` | Biểu đồ tĩnh |
> | `plotly` | Biểu đồ tương tác |
> | `scikit-learn` | Machine Learning |

### Bước 5 — Mở và chạy Jupyter Notebook

```bash
# Khởi động Jupyter
jupyter notebook notebooks/sales_analysis.ipynb

# Hoặc dùng JupyterLab (giao diện hiện đại hơn)
pip install jupyterlab
jupyter lab notebooks/sales_analysis.ipynb
```

**Chạy các cell theo thứ tự từ trên xuống dưới** (Shift+Enter hoặc nút Run)

---

## 📊 Nội Dung Notebook

### Cell 1 — Import thư viện
```python
import pyodbc, sqlalchemy, pandas, numpy
import matplotlib, seaborn, plotly
import sklearn
```

### Cell 2 — Kết nối SQL Server
```python
# Connection string pyodbc
conn_str = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost,1433;"
    "DATABASE=SalesDB;"
    "UID=sa; PWD=StrongPass123!;"
    "TrustServerCertificate=yes;"
)

# SQLAlchemy engine cho pandas
engine = create_engine("mssql+pyodbc://sa:pass@localhost/SalesDB?driver=...")
```

> **Tại sao dùng cả pyodbc và SQLAlchemy?**
> - `pyodbc`: kết nối trực tiếp, tốt cho chạy stored procedure, DDL
> - `SQLAlchemy`: wrapper cao cấp hơn, `pd.read_sql()` chỉ cần engine, không cần quản lý connection thủ công

### Cell 3 — Truy vấn dữ liệu
```python
# pd.read_sql(câu_SQL, engine) → DataFrame
df_products = pd.read_sql("SELECT p.*, c.CategoryName FROM Products p JOIN Categories c ...", engine)
df_orders   = pd.read_sql("SELECT o.*, c.FullName FROM Orders o JOIN Customers c ...", engine)
```

### Cell 4-7 — Trực quan hóa (8 biểu đồ)

| # | Biểu đồ | Thư viện | Mô tả |
|---|---|---|---|
| 1 | Bar + Pie | Matplotlib | Doanh thu theo danh mục |
| 2 | Line + Bar | Matplotlib | Xu hướng doanh thu theo tháng |
| 3 | Bar ngang | Matplotlib | Top 10 sản phẩm bán chạy |
| 4 | Heatmap | Seaborn | Doanh thu theo thành phố × danh mục |
| 5 | Line tương tác | Plotly | Trend theo tháng (hover được) |
| 6 | Confusion Matrix + Feature Importance | Matplotlib | Kết quả mô hình phân loại |
| 7 | Scatter + Bar | Matplotlib | Phân cụm khách hàng |
| 8 | Dashboard | Plotly | Tổng hợp 4 biểu đồ |

### Cell 8 — Machine Learning Model 1: Phân loại
```
Bài toán: Dự đoán đơn hàng Completed hay không
Thuật toán: Random Forest Classifier
Đặc trưng: TotalAmount, ItemCount, AvgPrice, PaymentCode, CityCode, CatCode
Nhãn: IsCompleted (0/1)
```

**Các bước:**
1. `LabelEncoder` → mã hóa text (City, PaymentMethod) thành số
2. `train_test_split` → chia 80% train / 20% test
3. `RandomForestClassifier.fit()` → huấn luyện
4. `classification_report` → đánh giá precision, recall, f1

### Cell 9 — Machine Learning Model 2: Dự đoán doanh thu
```
Bài toán: Dự đoán doanh thu tháng kế tiếp
Thuật toán: Random Forest Regressor
Đặc trưng: MonthIndex, Lag1, Lag2, Lag3, RollingMean3
Nhãn: TotalAmount (số thực)
```

**Các bước:**
1. Tạo đặc trưng LAG (doanh thu tháng trước)
2. Tạo đặc trưng Rolling Mean (trung bình 3 tháng)
3. `RandomForestRegressor.fit()` → huấn luyện
4. Đánh giá: MAE, RMSE, R²

### Cell 10 — Machine Learning Model 3: Phân cụm khách hàng
```
Bài toán: Phân khúc khách hàng theo hành vi mua
Thuật toán: K-Means Clustering
Đặc trưng RFM:
  - Recency  : ngày từ lần mua gần nhất
  - Frequency: số lần mua
  - Monetary : tổng tiền đã chi
```

**Các bước:**
1. Tính RFM cho từng khách hàng
2. `StandardScaler` → chuẩn hóa (K-Means nhạy với scale)
3. Elbow Method → chọn k tối ưu
4. `KMeans.fit_predict()` → gán nhãn cụm
5. Phân tích & đặt tên: VIP / Tiềm Năng / Ngủ Đông

---

## 🔧 Xử Lý Lỗi Thường Gặp

| Lỗi | Nguyên nhân | Giải pháp |
|---|---|---|
| `Can't open lib 'ODBC Driver 18'` | Chưa cài ODBC driver | Cài theo Bước 1 |
| `Login timeout expired` | Container chưa ready | `docker logs sqlserver_sales`, chờ thêm |
| `Login failed for user 'sa'` | Sai mật khẩu | Kiểm tra SA_PASSWORD trong docker-compose.yml |
| `Database 'SalesDB' not found` | Chưa chạy init_database.sql | Chạy lại Bước 3 |
| `ModuleNotFoundError` | Thiếu thư viện | `pip install -r requirements.txt` |

---

## 🚀 Lệnh Docker Hữu Ích

```bash
docker-compose up -d        # Khởi động (nền)
docker-compose down         # Dừng và xóa container
docker-compose restart      # Khởi động lại
docker ps                   # Xem container đang chạy
docker logs sqlserver_sales # Xem logs
docker exec -it sqlserver_sales bash  # Vào trong container
```

---

## 🛑 Dừng Dự Án

```bash
docker-compose down         # Dừng container, GIỮ dữ liệu (volume)
docker-compose down -v      # Dừng và XÓA LUÔN dữ liệu
```

---

## 📌 Tech Stack

- **Database**: Microsoft SQL Server 2022 (Docker)
- **ORM/Connector**: pyodbc + SQLAlchemy
- **Data Processing**: pandas, numpy
- **Visualization**: matplotlib, seaborn, plotly
- **Machine Learning**: scikit-learn (RandomForest, KMeans)
- **Notebook**: Jupyter Notebook
