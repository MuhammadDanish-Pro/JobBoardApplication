-- =====================================================
-- Job Board Application - Database Schema
-- Target: MySQL / MariaDB (phpMyAdmin)
-- =====================================================

CREATE DATABASE IF NOT EXISTS JobBoardApplication
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE JobBoardApplication;

-- -----------------------------------------------------
-- USER (supertype)
-- -----------------------------------------------------
CREATE TABLE `user` (
    user_id       INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password      VARCHAR(255) NOT NULL,  -- store a hash, never plain text
    phone_number  VARCHAR(20),
    usertype      ENUM('ADMIN','JOB_SEEKER','EMPLOYER') NOT NULL
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- COMPANY
-- -----------------------------------------------------
CREATE TABLE company (
    company_id       INT AUTO_INCREMENT PRIMARY KEY,
    company_name     VARCHAR(100) NOT NULL,
    company_address  VARCHAR(255),
    website          VARCHAR(255)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- ADMIN (subtype of USER)
-- -----------------------------------------------------
CREATE TABLE admin (
    admin_id   INT AUTO_INCREMENT PRIMARY KEY,
    position   VARCHAR(100),
    user_id    INT NOT NULL UNIQUE,
    CONSTRAINT fk_admin_user
        FOREIGN KEY (user_id) REFERENCES `user`(user_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- JOB_SEEKER (subtype of USER)
-- -----------------------------------------------------
CREATE TABLE job_seeker (
    seeker_id        INT AUTO_INCREMENT PRIMARY KEY,
    fullname         VARCHAR(100) NOT NULL,
    resume           VARCHAR(255),   -- file path / filename of uploaded resume
    work_experience  TEXT,
    education_level  VARCHAR(50),
    user_id          INT NOT NULL UNIQUE,
    CONSTRAINT fk_seeker_user
        FOREIGN KEY (user_id) REFERENCES `user`(user_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- EMPLOYER (subtype of USER, belongs to a COMPANY)
-- -----------------------------------------------------
CREATE TABLE employer (
    employer_id  INT AUTO_INCREMENT PRIMARY KEY,
    user_id      INT NOT NULL UNIQUE,
    company_id   INT NOT NULL,
    CONSTRAINT fk_employer_user
        FOREIGN KEY (user_id) REFERENCES `user`(user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_employer_company
        FOREIGN KEY (company_id) REFERENCES company(company_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- JOBS (posted by an EMPLOYER)
-- -----------------------------------------------------
CREATE TABLE jobs (
    jobs_id      INT AUTO_INCREMENT PRIMARY KEY,
    title        VARCHAR(150) NOT NULL,
    description  TEXT NOT NULL,
    salary       DECIMAL(10,2),
    type         ENUM('FULL_TIME','PART_TIME','CONTRACT','INTERNSHIP','FREELANCE') NOT NULL,
    employer_id  INT NOT NULL,
    CONSTRAINT fk_jobs_employer
        FOREIGN KEY (employer_id) REFERENCES employer(employer_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- APPLICATIONS (JOB_SEEKER applies to JOBS)
-- -----------------------------------------------------
CREATE TABLE applications (
    application_id  INT AUTO_INCREMENT PRIMARY KEY,
    cover_letter    TEXT,
    status          ENUM('PENDING','REVIEWED','ACCEPTED','REJECTED') NOT NULL DEFAULT 'PENDING',
    applied_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    jobs_id         INT NOT NULL,
    seeker_id       INT NOT NULL,
    CONSTRAINT fk_app_jobs
        FOREIGN KEY (jobs_id) REFERENCES jobs(jobs_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_app_seeker
        FOREIGN KEY (seeker_id) REFERENCES job_seeker(seeker_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT uq_app_job_seeker UNIQUE (jobs_id, seeker_id)  -- one application per job
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- JOB_SAVED (JOB_SEEKER bookmarks JOBS)
-- -----------------------------------------------------
CREATE TABLE job_saved (
    job_saved_id  INT AUTO_INCREMENT PRIMARY KEY,
    saved_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    jobs_id       INT NOT NULL,
    seeker_id     INT NOT NULL,
    CONSTRAINT fk_saved_jobs
        FOREIGN KEY (jobs_id) REFERENCES jobs(jobs_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_saved_seeker
        FOREIGN KEY (seeker_id) REFERENCES job_seeker(seeker_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT uq_saved_job_seeker UNIQUE (jobs_id, seeker_id)  -- can't save the same job twice
) ENGINE=InnoDB;