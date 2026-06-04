-- Database SQL untuk Aplikasi Restoran "Rasa Nusantara"
-- Buat database baru di phpMyAdmin: rasa_nusantara

CREATE DATABASE IF NOT EXISTS rasa_nusantara;
USE rasa_nusantara;

-- 1. Tabel users (Pelanggan)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Tabel admin
CREATE TABLE IF NOT EXISTS admin (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tambah akun default admin (password: admin123)
-- Menggunakan hash bcrypt aman
INSERT INTO admin (username, password, name) 
VALUES ('admin', '$2y$10$9XbyJgZ0fK3iL1WbS.kQ8OS9Z8vA1g1XW01hT7v7X0oOyeJq/Y6Xq', 'Administrator Rasa Nusantara')
ON DUPLICATE KEY UPDATE username=username;

-- 3. Tabel kategori
CREATE TABLE IF NOT EXISTS kategori (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(50) UNIQUE NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO kategori (nama_kategori) VALUES ('Makanan'), ('Minuman')
ON DUPLICATE KEY UPDATE nama_kategori=nama_kategori;

-- 4. Tabel menu (Daftar makanan dan minuman)
CREATE TABLE IF NOT EXISTS menu (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama_menu VARCHAR(100) NOT NULL,
    deskripsi TEXT NOT NULL,
    harga DECIMAL(12,2) NOT NULL,
    kategori_id INT NOT NULL,
    gambar VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (kategori_id) REFERENCES kategori(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tambahkan beberapa menu sampel Rasa Nusantara
INSERT INTO menu (nama_menu, deskripsi, harga, kategori_id, gambar) VALUES
('Nasi Goreng Spesial', 'Nasi goreng khas kemiri gurih legendaris disajikan dengan telur dadar gulung, ayam suwir empuk, acar segar, dan kerupuk udang renyah.', 25000.00, 1, 'nasi_goreng.jpg'),
('Rendang Sapi Minang', 'Rendang daging sapi pilihan dengan bumbu rempah kelapa asli Minang tradisional yang dimasak perlahan hingga meresap dan sangat lembut.', 35000.00, 1, 'rendang.jpg'),
('Sate Ayam Madura', 'Sate daging dada ayam pilihan empuk berlumur bumbu kacang gurih manis buatan sendiri khas Madura dengan irisan bawang merah & cabai asli, isi 10 tusuk.', 28000.00, 1, 'sate.jpg'),
('Soto Ayam Lamongan', 'Soto ayam hangat kaya rempah tradisional disajikan kuah kuning hangat nan segar, irisan telur, kol, soun, ayam matang suwir, dan koya gurih melimpah.', 22000.00, 1, 'soto.jpg'),
('Es Teh Manis Melati', 'Teh wangi melati seduhan premium tradisional disajikan manis dingin menyegarkan tenggorokan.', 5000.00, 2, 'es_teh.jpg'),
('Es Jeruk Peras Murni', 'Jeruk peras pilihan manis alami tanpa pemanis buatan, disajikan es dingin tinggi Vitamin C alami.', 8000.00, 2, 'es_jeruk.jpg'),
('Wedang Jahe Hangat', 'Seduhan rempah jahe emprit tradisional bakar dengan gula aren murni hangat berkhasiat memulihkan kebugaran tubuh.', 10000.00, 2, 'wedang_jahe.jpg'),
('Es Campur Nusantara', 'Sajian es serut manis nan meriah berisi alpukat legit Mentega, kelapa muda parut, agar-agar, cincau hitam kenyal ditambah kental manis nikmat.', 15000.00, 2, 'es_campur.jpg');

-- 5. Tabel cart (Sistem keranjang belanja lokal/session backup database)
CREATE TABLE IF NOT EXISTS cart (
    id INT AUTO_INCREMENT PRIMARY KEY,
    session_id VARCHAR(100) NOT NULL,
    menu_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (menu_id) REFERENCES menu(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Tabel orders (Pesanan masuk)
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_no VARCHAR(20) UNIQUE NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    customer_phone VARCHAR(20) NOT NULL,
    customer_address TEXT NOT NULL,
    customer_notes TEXT,
    payment_method VARCHAR(50) NOT NULL, -- QRIS, Transfer Bank, Cash On Delivery
    subtotal DECIMAL(12,2) NOT NULL,
    total_payment DECIMAL(12,2) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'Menunggu Pembayaran', -- Menunggu Pembayaran, Diproses, Selesai
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. Tabel order_detail
CREATE TABLE IF NOT EXISTS order_detail (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    menu_id INT NOT NULL,
    menu_name VARCHAR(100) NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. Tabel payments (Konfirmasi Bukti Transfer)
CREATE TABLE IF NOT EXISTS payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    bank_name VARCHAR(50) NOT NULL,
    sender_name VARCHAR(100) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    payment_proof VARCHAR(255) NOT NULL, -- Nama file bukti transfer yang diunggah
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
