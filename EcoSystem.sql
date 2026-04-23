
CREATE DATABASE EcoSystem;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    phone VARCHAR(20) NOT NULL UNIQUE CHECK (phone ~ '^\+7[0-9]{10}$'),
    email VARCHAR(255) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL CHECK (LENGTH(full_name) >= 2),
    user_type VARCHAR(50) NOT NULL DEFAULT 'individual' CHECK (user_type IN ('individual', 'ip', 'business')),
    inn VARCHAR(12) NULL UNIQUE CHECK (LENGTH(inn) = 10 OR LENGTH(inn) = 12),
    company_name VARCHAR(255) NULL,
    balance DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
    rating DECIMAL(3,2) NOT NULL DEFAULT 0 CHECK (rating BETWEEN 0 AND 5),
    completed_deals INT NOT NULL DEFAULT 0 CHECK (completed_deals >= 0),
    avatar_url TEXT NULL,
    bio TEXT NULL,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_sessions (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    refresh_token VARCHAR(500) NOT NULL,
    fingerprint VARCHAR(255) NULL,
    ip_address VARCHAR(45) NULL,
    user_agent TEXT NULL,
    expires_at TIMESTAMP NOT NULL,
    is_revoked BOOLEAN NOT NULL DEFAULT FALSE,
    last_activity TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_settings (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    language VARCHAR(10) NOT NULL DEFAULT 'ru',
    theme VARCHAR(20) NOT NULL DEFAULT 'light' CHECK (theme IN ('light', 'dark', 'system')),
    email_notifications JSONB NULL,
    push_notifications JSONB NULL,
    telegram_notifications JSONB NULL,
    telegram_chat_id VARCHAR(100) NULL,
    privacy_settings JSONB NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_verification (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    verification_type VARCHAR(50) NOT NULL CHECK (verification_type IN ('passport', 'gosuslugi', 'inn')),
    document_url TEXT NULL,
    verification_status VARCHAR(50) NOT NULL DEFAULT 'pending' CHECK (verification_status IN ('pending', 'approved', 'rejected')),
    admin_comment TEXT NULL,
    verified_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tech_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) NOT NULL UNIQUE,
    parent_id INT NULL REFERENCES tech_categories(id),
    level INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tech_brands (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    logo_url TEXT NULL,
    is_official BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tech_products (
    id SERIAL PRIMARY KEY,
    seller_id INT NOT NULL REFERENCES users(id),
    category_id INT NOT NULL REFERENCES tech_categories(id),
    brand_id INT NOT NULL REFERENCES tech_brands(id),
    title VARCHAR(255) NOT NULL CHECK (LENGTH(title) >= 3),
    description TEXT NULL,
    price DECIMAL(12,2) NOT NULL CHECK (price > 0),
    condition VARCHAR(50) NOT NULL CHECK (condition IN ('new', 'like_new', 'good', 'broken', 'for_parts')),
    year_of_manufacture INT NULL CHECK (year_of_manufacture BETWEEN 2000 AND EXTRACT(YEAR FROM CURRENT_DATE)),
    warranty_months INT NOT NULL DEFAULT 0 CHECK (warranty_months >= 0),
    imei VARCHAR(50) NULL,
    serial_number VARCHAR(100) NULL,
    images JSONB NULL,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    diagnostic_certificate TEXT NULL,
    views INT NOT NULL DEFAULT 0 CHECK (views >= 0),
    status VARCHAR(50) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'sold', 'archived', 'blocked')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tech_diagnostic_reports (
    id SERIAL PRIMARY KEY,
    tech_product_id INT NOT NULL REFERENCES tech_products(id),
    technician_id INT NOT NULL REFERENCES users(id),
    battery_health INT NULL CHECK (battery_health BETWEEN 0 AND 100),
    screen_condition VARCHAR(100) NULL,
    functions_tested JSONB NULL,
    defects JSONB NULL,
    photos_url JSONB NULL,
    final_grade VARCHAR(50) NOT NULL CHECK (final_grade IN ('A', 'B', 'C', 'D')),
    certificate_url TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tech_specs (
    id SERIAL PRIMARY KEY,
    product_id INT NOT NULL UNIQUE REFERENCES tech_products(id) ON DELETE CASCADE,
    ram_gb INT NULL CHECK (ram_gb > 0),
    storage_gb INT NULL CHECK (storage_gb > 0),
    color VARCHAR(50) NULL,
    screen_size_inches DECIMAL(4,2) NULL,
    processor VARCHAR(100) NULL,
    battery_mah INT NULL,
    camera_mp INT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE digital_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE digital_products (
    id SERIAL PRIMARY KEY,
    seller_id INT NOT NULL REFERENCES users(id),
    category_id INT NOT NULL REFERENCES digital_categories(id),
    title VARCHAR(255) NOT NULL CHECK (LENGTH(title) >= 3),
    description TEXT NULL,
    price DECIMAL(12,2) NOT NULL CHECK (price > 0),
    product_type VARCHAR(50) NOT NULL CHECK (product_type IN ('website', 'software', 'script', 'theme', 'plugin', 'asset')),
    license_type VARCHAR(50) NOT NULL DEFAULT 'perpetual' CHECK (license_type IN ('perpetual', 'subscription', 'single_use', 'oem')),
    delivery_method VARCHAR(50) NOT NULL DEFAULT 'download_link' CHECK (delivery_method IN ('download_link', 'source_code', 'service_hours')),
    file_url TEXT NULL,
    demo_url TEXT NULL,
    requirements TEXT NULL,
    documentation_url TEXT NULL,
    images JSONB NULL,
    is_open_source BOOLEAN NOT NULL DEFAULT FALSE,
    is_encrypted BOOLEAN NOT NULL DEFAULT FALSE,
    views INT NOT NULL DEFAULT 0 CHECK (views >= 0),
    downloads INT NOT NULL DEFAULT 0 CHECK (downloads >= 0),
    status VARCHAR(50) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'sold', 'archived', 'blocked')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE digital_licenses (
    id SERIAL PRIMARY KEY,
    digital_product_id INT NOT NULL REFERENCES digital_products(id),
    buyer_id INT NOT NULL REFERENCES users(id),
    license_key VARCHAR(255) NOT NULL UNIQUE,
    license_type VARCHAR(50) NOT NULL CHECK (license_type IN ('perpetual', 'subscription', 'single_use', 'oem')),
    expires_at TIMESTAMP NULL,
    is_activated BOOLEAN NOT NULL DEFAULT FALSE,
    activated_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE jobs (
    id SERIAL PRIMARY KEY,
    company_id INT NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL CHECK (LENGTH(title) >= 3),
    description TEXT NOT NULL,
    requirements JSONB NULL,
    responsibilities JSONB NULL,
    conditions JSONB NULL,
    salary_min DECIMAL(12,2) NULL CHECK (salary_min > 0),
    salary_max DECIMAL(12,2) NULL CHECK (salary_max > 0),
    salary_currency VARCHAR(3) NOT NULL DEFAULT 'RUB',
    employment_type VARCHAR(50) NULL CHECK (employment_type IN ('full_time', 'part_time', 'contract', 'internship', 'remote')),
    work_format VARCHAR(50) NULL CHECK (work_format IN ('remote', 'hybrid', 'office')),
    location VARCHAR(255) NULL,
    experience VARCHAR(50) NULL CHECK (experience IN ('no_experience', '1-3_years', '3-6_years', '6+_years')),
    skills JSONB NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    views INT NOT NULL DEFAULT 0 CHECK (views >= 0),
    responses_count INT NOT NULL DEFAULT 0 CHECK (responses_count >= 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE job_applications (
    id SERIAL PRIMARY KEY,
    job_id INT NOT NULL REFERENCES jobs(id),
    candidate_id INT NOT NULL REFERENCES users(id),
    cover_letter TEXT NULL,
    portfolio_links JSONB NULL,
    expected_salary DECIMAL(12,2) NULL CHECK (expected_salary > 0),
    match_score DECIMAL(5,2) NULL CHECK (match_score BETWEEN 0 AND 100),
    status VARCHAR(50) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'viewed', 'interview', 'accepted', 'rejected', 'archived')),
    interview_date TIMESTAMP NULL,
    feedback TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE transactions (
    id SERIAL PRIMARY KEY,
    buyer_id INT NOT NULL REFERENCES users(id),
    seller_id INT NOT NULL REFERENCES users(id),
    deal_type VARCHAR(50) NOT NULL CHECK (deal_type IN ('tech', 'digital')),
    deal_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    commission DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (commission >= 0),
    status VARCHAR(50) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'held', 'released', 'refunded')),
    payment_method VARCHAR(50) NULL CHECK (payment_method IN ('card', 'sbp', 'wallet')),
    buyer_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    seller_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    completed_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cart_items (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id),
    product_type VARCHAR(50) NOT NULL CHECK (product_type IN ('tech', 'digital')),
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    price_at_add DECIMAL(12,2) NOT NULL CHECK (price_at_add > 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_type, product_id)
);

CREATE TABLE reviews (
    id SERIAL PRIMARY KEY,
    author_id INT NOT NULL REFERENCES users(id),
    target_id INT NOT NULL REFERENCES users(id),
    deal_type VARCHAR(50) NOT NULL CHECK (deal_type IN ('tech', 'digital')),
    deal_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT NULL,
    advantages TEXT NULL,
    disadvantages TEXT NULL,
    is_verified_purchase BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE complaints (
    id SERIAL PRIMARY KEY,
    complainant_id INT NOT NULL REFERENCES users(id),
    target_type VARCHAR(50) NOT NULL CHECK (target_type IN ('user', 'product_tech', 'product_digital', 'review', 'job')),
    target_id INT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    description TEXT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'reviewed', 'resolved', 'rejected')),
    moderator_id INT NULL REFERENCES users(id),
    resolution TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP NULL
);

CREATE TABLE notifications (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL CHECK (type IN ('deal_update', 'message', 'application_status', 'system', 'promo')),
    channel VARCHAR(50) NOT NULL DEFAULT 'inapp' CHECK (channel IN ('inapp', 'email', 'telegram', 'push')),
    title VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    data JSONB NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    is_sent BOOLEAN NOT NULL DEFAULT FALSE,
    sent_at TIMESTAMP NULL,
    read_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE conversations (
    id SERIAL PRIMARY KEY,
    participant_ids JSONB NOT NULL,
    deal_id INT NULL,
    deal_type VARCHAR(50) NULL CHECK (deal_type IN ('tech', 'digital', 'job')),
    last_message TEXT NULL,
    last_message_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE messages (
    id SERIAL PRIMARY KEY,
    conversation_id INT NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    sender_id INT NOT NULL REFERENCES users(id),
    message_type VARCHAR(50) NOT NULL DEFAULT 'text' CHECK (message_type IN ('text', 'image', 'file', 'system')),
    content TEXT NOT NULL,
    attachments JSONB NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    read_at TIMESTAMP NULL,
    is_deleted_for_sender BOOLEAN NOT NULL DEFAULT FALSE,
    is_deleted_for_receiver BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE favorites (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    item_type VARCHAR(50) NOT NULL CHECK (item_type IN ('tech', 'digital', 'job')),
    item_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, item_type, item_id)
);

CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_user_type ON users(user_type);

CREATE INDEX idx_tech_products_seller_id ON tech_products(seller_id);
CREATE INDEX idx_tech_products_category_id ON tech_products(category_id);
CREATE INDEX idx_tech_products_brand_id ON tech_products(brand_id);
CREATE INDEX idx_tech_products_status ON tech_products(status);
CREATE INDEX idx_tech_products_price ON tech_products(price);

CREATE INDEX idx_digital_products_seller_id ON digital_products(seller_id);
CREATE INDEX idx_digital_products_category_id ON digital_products(category_id);
CREATE INDEX idx_digital_products_status ON digital_products(status);

CREATE INDEX idx_jobs_company_id ON jobs(company_id);
CREATE INDEX idx_jobs_is_active ON jobs(is_active);
CREATE INDEX idx_jobs_employment_type ON jobs(employment_type);

CREATE INDEX idx_job_applications_job_id ON job_applications(job_id);
CREATE INDEX idx_job_applications_candidate_id ON job_applications(candidate_id);
CREATE INDEX idx_job_applications_status ON job_applications(status);

CREATE INDEX idx_transactions_buyer_id ON transactions(buyer_id);
CREATE INDEX idx_transactions_seller_id ON transactions(seller_id);
CREATE INDEX idx_transactions_status ON transactions(status);

CREATE INDEX idx_reviews_target_id ON reviews(target_id);
CREATE INDEX idx_reviews_author_id ON reviews(author_id);

CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);

CREATE INDEX idx_messages_conversation_id ON messages(conversation_id);
CREATE INDEX idx_messages_sender_id ON messages(sender_id);


CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_tech_products_updated_at BEFORE UPDATE ON tech_products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_digital_products_updated_at BEFORE UPDATE ON digital_products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_jobs_updated_at BEFORE UPDATE ON jobs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_job_applications_updated_at BEFORE UPDATE ON job_applications
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_settings_updated_at BEFORE UPDATE ON user_settings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_tech_specs_updated_at BEFORE UPDATE ON tech_specs
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_reviews_updated_at BEFORE UPDATE ON reviews
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_cart_items_updated_at BEFORE UPDATE ON cart_items
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DO $$
BEGIN
    RAISE NOTICE 'База данных EcoSystem успешно создана!';
    RAISE NOTICE 'Все таблицы, индексы и триггеры настроены для PostgreSQL.';
END $$;