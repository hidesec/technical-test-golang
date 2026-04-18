-- DB Schema: Basic Chat Messaging System
-- Database: PostgreSQL
--
-- Alasan memilih SQL (PostgreSQL):
-- 1. Data chat bersifat relasional (users, conversations, participants, messages) sehingga
--    relational DB sangat cocok untuk menjaga integritas referensial antar tabel.
-- 2. ACID transactions penting untuk update status pesan (pending→sent→read) agar tidak terjadi
--    inkonsistensi data.
-- 3. Query kompleks seperti "ambil semua pesan dari group X yang belum dibaca user Y" lebih
--    mudah dan efisien dengan SQL JOIN dibanding noSQL.
-- 4. Schema yang terstruktur membantu enforce business rules (1 nomor HP = 1 akun, role admin/member).

-- ============================================================
-- TABLE: users
-- Menyimpan data akun pengguna. 1 nomor HP = 1 akun (UNIQUE).
-- ============================================================
CREATE TABLE users (
    id          BIGSERIAL PRIMARY KEY,
    phone       VARCHAR(20)  NOT NULL UNIQUE,  -- 1 phone = 1 account
    name        VARCHAR(100) NOT NULL,
    avatar_url  TEXT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- TABLE: conversations
-- Menyimpan percakapan (1-on-1 atau group).
-- type: 'direct' | 'group'
-- ============================================================
CREATE TABLE conversations (
    id          BIGSERIAL PRIMARY KEY,
    type        VARCHAR(10)  NOT NULL CHECK (type IN ('direct', 'group')),
    name        VARCHAR(100),           -- NULL untuk direct; wajib untuk group
    created_by  BIGINT       NOT NULL REFERENCES users(id),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- TABLE: conversation_participants
-- Mapping user ke conversation beserta role-nya.
-- role: 'admin' (pembuat group / yang diangkat admin) | 'member'
-- Untuk direct conversation, kedua peserta bisa di-set sebagai 'member'.
-- ============================================================
CREATE TABLE conversation_participants (
    id              BIGSERIAL PRIMARY KEY,
    conversation_id BIGINT      NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    user_id         BIGINT      NOT NULL REFERENCES users(id),
    role            VARCHAR(10) NOT NULL DEFAULT 'member' CHECK (role IN ('admin', 'member')),
    joined_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    left_at         TIMESTAMPTZ,         -- NULL = masih aktif di group
    UNIQUE (conversation_id, user_id)
);

-- ============================================================
-- TABLE: messages
-- Menyimpan pesan. Mendukung text, image, dan file.
-- content_type: 'text' | 'image' | 'file'
-- ============================================================
CREATE TABLE messages (
    id              BIGSERIAL PRIMARY KEY,
    conversation_id BIGINT       NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    sender_id       BIGINT       NOT NULL REFERENCES users(id),
    content_type    VARCHAR(10)  NOT NULL DEFAULT 'text' CHECK (content_type IN ('text', 'image', 'file')),
    body            TEXT,                -- isi pesan teks
    file_url        TEXT,                -- URL file/gambar jika content_type != 'text'
    file_name       VARCHAR(255),        -- nama asli file
    file_size       BIGINT,              -- ukuran file dalam bytes
    reply_to_id     BIGINT REFERENCES messages(id),  -- opsional: reply ke pesan tertentu
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    deleted_at      TIMESTAMPTZ          -- soft delete
);

-- ============================================================
-- TABLE: message_receipts
-- Menyimpan status pesan per penerima (pending/sent/read).
-- Digunakan untuk tracking read receipt di group maupun direct chat.
-- Setiap penerima (bukan sender) punya 1 baris per pesan.
-- status: 'pending' (belum terkirim) | 'sent' (terkirim) | 'read' (sudah dibaca)
-- ============================================================
CREATE TABLE message_receipts (
    id          BIGSERIAL PRIMARY KEY,
    message_id  BIGINT      NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id     BIGINT      NOT NULL REFERENCES users(id),  -- penerima (bukan sender)
    status      VARCHAR(10) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'sent', 'read')),
    sent_at     TIMESTAMPTZ,
    read_at     TIMESTAMPTZ,
    UNIQUE (message_id, user_id)
);

-- ============================================================
-- INDEXES untuk optimasi query umum
-- ============================================================
CREATE INDEX idx_conv_participants_user    ON conversation_participants(user_id);
CREATE INDEX idx_conv_participants_conv    ON conversation_participants(conversation_id);
CREATE INDEX idx_messages_conversation     ON messages(conversation_id, created_at DESC);
CREATE INDEX idx_messages_sender           ON messages(sender_id);
CREATE INDEX idx_receipts_message          ON message_receipts(message_id);
CREATE INDEX idx_receipts_user_status      ON message_receipts(user_id, status);

-- ============================================================
-- CONTOH SKENARIO TAMBAHAN
-- ============================================================

-- Skenario: Cek apakah user boleh mengirim pesan di group
-- (hanya admin dan member aktif yang boleh)
-- SELECT role FROM conversation_participants
-- WHERE conversation_id = $1 AND user_id = $2 AND left_at IS NULL;

-- Skenario: Ambil semua pesan belum dibaca user di semua conversation
-- SELECT m.*, mr.status
-- FROM message_receipts mr
-- JOIN messages m ON m.id = mr.message_id
-- WHERE mr.user_id = $1 AND mr.status != 'read' AND m.deleted_at IS NULL
-- ORDER BY m.created_at DESC;

-- Skenario: Admin hapus member dari group
-- UPDATE conversation_participants
-- SET left_at = NOW()
-- WHERE conversation_id = $1 AND user_id = $2;
