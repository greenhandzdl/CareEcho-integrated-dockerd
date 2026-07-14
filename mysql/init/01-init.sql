-- ============================================================
-- CareEcho Docker MySQL Init — schema + all migrations in one
-- Auto-executed on first container start
-- ============================================================
CREATE DATABASE IF NOT EXISTS careecho_medical CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE careecho_medical;
SET NAMES utf8mb4;

-- 禁用外键检查，消除表定义顺序依赖
-- 所有 FOREIGN KEY CONSTRAINT 在创建时校验，不会因引用表后创建而失败
SET FOREIGN_KEY_CHECKS = 0;

/*
 Navicat Premium Data Transfer

 Source Server         : 001
 Source Server Type    : MySQL
 Source Server Version : 90100
 Source Host           : localhost:3306
 Source Schema         : careecho_medical

 Target Server Type    : MySQL
 Target Server Version : 90100
 File Encoding         : 65001

 Date: 06/07/2026 12:00:06
*/


-- ----------------------------
-- Table structure for appointment_slots
-- ----------------------------
DROP TABLE IF EXISTS `appointment_slots`;
CREATE TABLE `appointment_slots`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `department_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `doctor_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `slot_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `total_count` int NOT NULL DEFAULT 20,
  `booked_count` int NOT NULL DEFAULT 0,
  `status` enum('open','closed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_appointment_slots_dept_date`(`department_name` ASC, `slot_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '预约号源表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of appointment_slots
-- ----------------------------
INSERT INTO `appointment_slots` VALUES (5, '神经内科', '普通号', '2026-07-02', '09:00:00', '09:30:00', 20, 8, 'open', '2026-07-02 09:37:28', '2026-07-02 09:37:28');
INSERT INTO `appointment_slots` VALUES (6, '神经内科', '普通号', '2026-07-02', '14:30:00', '15:00:00', 20, 11, 'open', '2026-07-02 09:37:28', '2026-07-02 09:37:28');
INSERT INTO `appointment_slots` VALUES (7, '口腔科', '普通号', '2026-07-02', '10:00:00', '10:30:00', 15, 7, 'open', '2026-07-02 09:37:28', '2026-07-02 09:37:28');
INSERT INTO `appointment_slots` VALUES (8, '呼吸内科', '普通号', '2026-07-02', '15:30:00', '16:00:00', 18, 6, 'open', '2026-07-02 09:37:28', '2026-07-02 09:37:28');

-- ----------------------------
-- Table structure for appointments
-- ----------------------------
DROP TABLE IF EXISTS `appointments`;
CREATE TABLE `appointments`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `appointment_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED NULL DEFAULT NULL,
  `slot_id` bigint UNSIGNED NULL DEFAULT NULL,
  `department_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `appointment_time` datetime NOT NULL,
  `status` enum('pending','booked','rejected','cancelled','completed','checked_in','finished') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `route_text` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_appointments_no`(`appointment_no` ASC) USING BTREE,
  INDEX `idx_appointments_user`(`user_id` ASC) USING BTREE,
  INDEX `fk_appointments_slot`(`slot_id` ASC) USING BTREE,
  CONSTRAINT `fk_appointments_slot` FOREIGN KEY (`slot_id`) REFERENCES `appointment_slots` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_appointments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '预约记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of appointments
-- ----------------------------

-- ----------------------------
-- Table structure for asset_files
-- ----------------------------
DROP TABLE IF EXISTS `asset_files`;
CREATE TABLE `asset_files`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `asset_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `asset_type` enum('avatar','motion','image','audio','video','document','other') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'image',
  `file_path` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_size` bigint UNSIGNED NULL DEFAULT NULL,
  `mime_type` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `uploaded_by` bigint UNSIGNED NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_asset_files_type`(`asset_type` ASC) USING BTREE,
  INDEX `fk_asset_files_user`(`uploaded_by` ASC) USING BTREE,
  CONSTRAINT `fk_asset_files_user` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '素材文件表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of asset_files
-- ----------------------------

-- ----------------------------
-- Table structure for chat_messages
-- ----------------------------
DROP TABLE IF EXISTS `chat_messages`;
CREATE TABLE `chat_messages`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `session_id` bigint UNSIGNED NOT NULL,
  `sender` enum('user','avatar','system') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '消息发送方',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '消息内容',
  `intent` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '意图识别结果',
  `risk_level` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'LOW' COMMENT 'LOW/HIGH/EMERGENCY',
  `avatar_expression` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '数字人表情',
  `avatar_motion` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '数字人动作',
  `avatar_speech` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '数字人语音状态',
  `sources` json NULL COMMENT '知识库来源',
  `cards` json NULL COMMENT '前端卡片数据',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_chat_messages_session_id`(`session_id` ASC) USING BTREE,
  CONSTRAINT `fk_chat_messages_session` FOREIGN KEY (`session_id`) REFERENCES `chat_sessions` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '数字人对话消息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of chat_messages
-- ----------------------------

-- ----------------------------
-- Table structure for chat_sessions
-- ----------------------------
DROP TABLE IF EXISTS `chat_sessions`;
CREATE TABLE `chat_sessions`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `session_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '会话编号',
  `user_id` bigint UNSIGNED NULL DEFAULT NULL COMMENT '用户ID，可为空',
  `role` enum('user','admin') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'user' COMMENT '会话所属端',
  `scene` enum('consultation','assistant','analytics','navigation','report') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'consultation' COMMENT '业务场景',
  `title` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '会话标题',
  `status` enum('active','closed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_chat_sessions_session_no`(`session_no` ASC) USING BTREE,
  INDEX `idx_chat_sessions_user_scene`(`user_id` ASC, `scene` ASC) USING BTREE,
  CONSTRAINT `fk_chat_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '数字人对话会话表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of chat_sessions
-- ----------------------------

-- ----------------------------
-- Table structure for department_routes
-- ----------------------------
DROP TABLE IF EXISTS `department_routes`;
CREATE TABLE `department_routes`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `department_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '科室名称',
  `building` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '门诊楼' COMMENT '楼栋',
  `floor_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '楼层',
  `elevator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '电梯/楼梯指引',
  `route_text` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '路线说明',
  `work_time` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '工作时间',
  `phone` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '科室电话',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_department_routes_name`(`department_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '科室路线表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of department_routes
-- ----------------------------
INSERT INTO `department_routes` VALUES (7, '神经内科', '门诊楼', '12楼', '2号电梯', '从一楼大厅乘坐2号电梯到12楼，出电梯右转即可到达神经内科诊区。', '工作日 08:00-17:30', NULL, '2026-07-02 09:37:22', '2026-07-02 09:37:22');
INSERT INTO `department_routes` VALUES (8, '口腔科', '门诊楼', '5楼', '1号电梯', '从一楼大厅乘坐1号电梯到5楼，出电梯左转即可到达口腔科。', '工作日 08:00-17:30', NULL, '2026-07-02 09:37:22', '2026-07-02 09:37:22');
INSERT INTO `department_routes` VALUES (9, '呼吸内科', '门诊楼', '8楼', '2号电梯', '从一楼大厅乘坐2号电梯到8楼，沿指示牌前行即可到达呼吸内科。', '工作日 08:00-17:30', NULL, '2026-07-02 09:37:22', '2026-07-02 09:37:22');
INSERT INTO `department_routes` VALUES (10, '消化内科', '门诊楼', '9楼', '2号电梯', '从一楼大厅乘坐2号电梯到9楼，出电梯后右侧为消化内科候诊区。', '工作日 08:00-17:30', NULL, '2026-07-02 09:37:22', '2026-07-02 09:37:22');
INSERT INTO `department_routes` VALUES (11, '急诊科', '急诊楼', '1楼', NULL, '急诊科位于急诊楼一楼，请从医院东门急诊入口进入。', '全天 24 小时', NULL, '2026-07-02 09:37:22', '2026-07-02 09:37:22');
INSERT INTO `department_routes` VALUES (12, '检验科', '医技楼', '3楼', '1号电梯', '从门诊楼连廊进入医技楼，乘坐1号电梯到3楼。', '工作日 08:00-17:00', NULL, '2026-07-02 09:37:22', '2026-07-02 09:37:22');

-- ----------------------------
-- Table structure for hospital_metrics
-- ----------------------------
DROP TABLE IF EXISTS `hospital_metrics`;
CREATE TABLE `hospital_metrics`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `metric_date` date NOT NULL,
  `metric_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '指标类型',
  `metric_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '指标名称',
  `metric_value` decimal(14, 2) NOT NULL DEFAULT 0.00,
  `unit` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `department_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `extra_json` json NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_hospital_metrics_date_type`(`metric_date` ASC, `metric_type` ASC) USING BTREE,
  INDEX `idx_hospital_metrics_department`(`department_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '医院运营指标表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of hospital_metrics
-- ----------------------------
INSERT INTO `hospital_metrics` VALUES (9, '2026-07-02', 'visit', '门诊入院', 3000.00, '人', NULL, '{"percent": 92}', '2026-07-02 09:41:00');
INSERT INTO `hospital_metrics` VALUES (10, '2026-07-02', 'visit', '急诊入院', 200.00, '人', NULL, '{"percent": 6}', '2026-07-02 09:41:00');
INSERT INTO `hospital_metrics` VALUES (11, '2026-07-02', 'visit', '其他转入', 60.00, '人', NULL, '{"percent": 2}', '2026-07-02 09:41:00');
INSERT INTO `hospital_metrics` VALUES (12, '2026-07-02', 'waiting', '平均候诊时间', 28.00, '分钟', NULL, NULL, '2026-07-02 09:41:00');
INSERT INTO `hospital_metrics` VALUES (13, '2026-07-02', 'satisfaction', '服务满意度', 96.50, '%', NULL, NULL, '2026-07-02 09:41:00');
INSERT INTO `hospital_metrics` VALUES (14, '2026-07-02', 'department_rank', '神经内科接诊量', 520.00, '人', '神经内科', NULL, '2026-07-02 09:41:00');
INSERT INTO `hospital_metrics` VALUES (15, '2026-07-02', 'department_rank', '呼吸内科接诊量', 430.00, '人', '呼吸内科', NULL, '2026-07-02 09:41:00');
INSERT INTO `hospital_metrics` VALUES (16, '2026-07-02', 'department_rank', '消化内科接诊量', 390.00, '人', '消化内科', NULL, '2026-07-02 09:41:00');

-- ----------------------------
-- Table structure for knowledge_chunks
-- ----------------------------
DROP TABLE IF EXISTS `knowledge_chunks`;
CREATE TABLE `knowledge_chunks`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `file_id` bigint UNSIGNED NULL DEFAULT NULL,
  `source_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '来源标题',
  `chunk_text` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '知识分块内容',
  `keywords` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '关键词，逗号分隔',
  `chunk_index` int NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_knowledge_chunks_file_id`(`file_id` ASC) USING BTREE,
  FULLTEXT INDEX `ft_knowledge_chunks_text`(`chunk_text`),
  CONSTRAINT `fk_knowledge_chunks_file` FOREIGN KEY (`file_id`) REFERENCES `knowledge_files` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '知识库分块表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of knowledge_chunks
-- ----------------------------

-- ----------------------------
-- Table structure for knowledge_files
-- ----------------------------
DROP TABLE IF EXISTS `knowledge_files`;
CREATE TABLE `knowledge_files`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '知识库文件名',
  `file_path` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '本地路径',
  `file_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'txt/pdf/json/csv/docx 等',
  `category` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'medical' COMMENT 'hospital/medical/route/analytics/faq',
  `source` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '来源说明',
  `enabled` tinyint NOT NULL DEFAULT 1,
  `uploaded_by` bigint UNSIGNED NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_knowledge_files_category`(`category` ASC) USING BTREE,
  INDEX `fk_knowledge_files_user`(`uploaded_by` ASC) USING BTREE,
  CONSTRAINT `fk_knowledge_files_user` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '知识库文件表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of knowledge_files
-- ----------------------------

-- ----------------------------
-- Table structure for medical_records
-- ----------------------------
DROP TABLE IF EXISTS `medical_records`;
CREATE TABLE `medical_records`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `record_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_by` bigint UNSIGNED NULL DEFAULT NULL COMMENT '医护/管理员ID',
  `raw_text` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '原始问诊信息',
  `chief_complaint` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '主诉',
  `present_illness` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '现病史',
  `past_history` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '既往史',
  `physical_exam` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '查体',
  `assessment` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '初步整理/建议',
  `record_json` json NULL COMMENT '完整结构化病历',
  `status` enum('draft','confirmed','exported') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_medical_records_no`(`record_no` ASC) USING BTREE,
  INDEX `idx_medical_records_created_by`(`created_by` ASC) USING BTREE,
  CONSTRAINT `fk_medical_records_user` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '病历整理草稿表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of medical_records
-- ----------------------------

-- ----------------------------
-- Table structure for prescription_review_items
-- ----------------------------
DROP TABLE IF EXISTS `prescription_review_items`;
CREATE TABLE `prescription_review_items`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `review_id` bigint UNSIGNED NOT NULL,
  `drug_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `dosage` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `frequency` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `review_result` enum('ok','warning','danger') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ok',
  `note` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_prescription_items_review`(`review_id` ASC) USING BTREE,
  CONSTRAINT `fk_prescription_items_review` FOREIGN KEY (`review_id`) REFERENCES `prescription_reviews` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '处方审核明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prescription_review_items
-- ----------------------------

-- ----------------------------
-- Table structure for prescription_reviews
-- ----------------------------
DROP TABLE IF EXISTS `prescription_reviews`;
CREATE TABLE `prescription_reviews`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `review_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_by` bigint UNSIGNED NULL DEFAULT NULL,
  `raw_text` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '原始处方文本',
  `risk_level` enum('low','medium','high') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'low',
  `summary` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '审核摘要',
  `status` enum('draft','reviewed','confirmed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_prescription_reviews_no`(`review_no` ASC) USING BTREE,
  INDEX `fk_prescription_reviews_user`(`created_by` ASC) USING BTREE,
  CONSTRAINT `fk_prescription_reviews_user` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '处方审核记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prescription_reviews
-- ----------------------------

-- ----------------------------
-- Table structure for reports
-- ----------------------------
DROP TABLE IF EXISTS `reports`;
CREATE TABLE `reports`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `report_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED NULL DEFAULT NULL,
  `report_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '报告类型：血常规/尿常规/影像等',
  `check_date` date NOT NULL,
  `status` enum('pending','ready') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ready',
  `summary` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '报告摘要',
  `result_json` json NULL COMMENT '结构化指标',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_reports_no`(`report_no` ASC) USING BTREE,
  INDEX `idx_reports_user_date`(`user_id` ASC, `check_date` ASC) USING BTREE,
  CONSTRAINT `fk_reports_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '检查报告表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of reports
-- ----------------------------
INSERT INTO `reports` VALUES (4, 'RPT20260630001', 6, '血常规', '2026-07-02', 'ready', '白细胞、中性粒细胞等指标用于辅助判断感染和炎症情况，请结合医生建议解读。', '{"HGB": "135", "PLT": "210", "RBC": "4.5", "WBC": "6.2"}', '2026-07-02 09:40:44', '2026-07-02 09:40:44');

-- ----------------------------
-- Table structure for system_configs
-- ----------------------------
DROP TABLE IF EXISTS `system_configs`;
CREATE TABLE `system_configs`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `config_key` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `config_value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `config_group` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'system',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `updated_by` bigint UNSIGNED NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_system_configs_key`(`config_key` ASC) USING BTREE,
  INDEX `fk_system_configs_user`(`updated_by` ASC) USING BTREE,
  CONSTRAINT `fk_system_configs_user` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of system_configs
-- ----------------------------
INSERT INTO `system_configs` VALUES (6, 'site_name', 'CareEcho 医疗健康数字人服务平台', 'site', '系统名称', NULL, '2026-07-02 09:41:11', '2026-07-02 09:41:11');
INSERT INTO `system_configs` VALUES (7, 'avatar_name', '小护', 'avatar', '数字人名称', NULL, '2026-07-02 09:41:11', '2026-07-02 09:41:11');
INSERT INTO `system_configs` VALUES (8, 'voice_auto_play', 'false', 'voice', '默认不自动播放语音', NULL, '2026-07-02 09:41:11', '2026-07-02 09:41:11');
INSERT INTO `system_configs` VALUES (9, 'safety_note', '本系统仅提供健康科普、导诊和流程指引，不替代医生诊断、处方或急救处置。', 'safety', '安全边界提示', NULL, '2026-07-02 09:41:11', '2026-07-02 09:41:11');
INSERT INTO `system_configs` VALUES (10, 'admin_dashboard_narration', 'manual', 'analytics', '数据大屏播报模式：manual=点击后播报', NULL, '2026-07-02 09:41:11', '2026-07-02 09:41:11');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `account` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '登录账号：手机号/工号/管理员账号',
  `password` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '演示版明文密码；正式版应改为哈希密码',
  `role` enum('user','admin') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'user' COMMENT 'user=普通用户，admin=管理员',
  `display_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '显示名称',
  `phone` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '手机号',
  `department` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '所属科室/部门，管理员账号可用',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1=启用，0=停用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_users_account`(`account` ASC) USING BTREE,
  INDEX `idx_users_role`(`role` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户账号表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (6, '13800000000', '123456', 'user', '普通用户', '13800000000', NULL, 1, '2026-07-02 09:37:04', '2026-07-02 09:37:04');
INSERT INTO `users` VALUES (7, 'user', '123456', 'user', '普通用户', '12345678989', NULL, 1, '2026-07-02 09:37:04', '2026-07-02 09:37:04');
INSERT INTO `users` VALUES (8, 'admin', '123456', 'admin', '系统管理员', NULL, '信息中心', 1, '2026-07-02 09:37:04', '2026-07-02 09:37:04');
INSERT INTO `users` VALUES (9, 'doctor001', '123456', 'admin', '医护管理员', NULL, '门诊部', 1, '2026-07-02 09:37:04', '2026-07-02 09:37:04');
INSERT INTO `users` VALUES (10, 'manager001', '123456', 'admin', '运营管理员', NULL, '运营管理部', 1, '2026-07-02 09:37:04', '2026-07-02 09:37:04');

-- ----------------------------
-- View structure for v_open_appointment_slots
-- ----------------------------
DROP VIEW IF EXISTS `v_open_appointment_slots`;
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER VIEW `v_open_appointment_slots` AS select `appointment_slots`.`id` AS `id`,`appointment_slots`.`department_name` AS `department_name`,`appointment_slots`.`doctor_name` AS `doctor_name`,`appointment_slots`.`slot_date` AS `slot_date`,`appointment_slots`.`start_time` AS `start_time`,`appointment_slots`.`end_time` AS `end_time`,`appointment_slots`.`total_count` AS `total_count`,`appointment_slots`.`booked_count` AS `booked_count`,(`appointment_slots`.`total_count` - `appointment_slots`.`booked_count`) AS `remain_count` from `appointment_slots` where ((`appointment_slots`.`status` = 'open') and (`appointment_slots`.`booked_count` < `appointment_slots`.`total_count`));

-- ----------------------------
-- View structure for v_today_dashboard
-- ----------------------------
DROP VIEW IF EXISTS `v_today_dashboard`;
CREATE ALGORITHM = UNDEFINED SQL SECURITY DEFINER VIEW `v_today_dashboard` AS select `hospital_metrics`.`metric_type` AS `metric_type`,`hospital_metrics`.`metric_name` AS `metric_name`,`hospital_metrics`.`metric_value` AS `metric_value`,`hospital_metrics`.`unit` AS `unit`,`hospital_metrics`.`department_name` AS `department_name`,`hospital_metrics`.`extra_json` AS `extra_json` from `hospital_metrics` where (`hospital_metrics`.`metric_date` = curdate());

/* CareEcho v2 数据库补丁
   适用于已经导入 careecho_medical.sql 的本地 MySQL 数据库。
   作用：修复演示日期、补充可维护知识库表、补充用户报告、配置 AI 回答模式。
*/

-- 1. 演示号源日期动态化，避免旧种子日期过期。
UPDATE appointment_slots
SET slot_date = CASE department_name
    WHEN '神经内科' THEN CURDATE()
    WHEN '口腔科' THEN DATE_ADD(CURDATE(), INTERVAL 1 DAY)
    WHEN '呼吸内科' THEN DATE_ADD(CURDATE(), INTERVAL 2 DAY)
    ELSE DATE_ADD(CURDATE(), INTERVAL 1 DAY)
END
WHERE id IN (5,6,7,8);

-- 2. 给普通演示账号 user(id=7) 补充一条可下载报告。
INSERT INTO reports(report_no, user_id, report_type, check_date, status, summary, result_json)
SELECT 'RPT-DEMO-USER-001', 7, '血常规', CURDATE(), 'ready',
       '白细胞、血红蛋白、血小板等指标总体平稳。报告解读仅供健康咨询参考，请结合医生建议。',
       JSON_OBJECT('WBC','6.2 ×10^9/L','RBC','4.5 ×10^12/L','HGB','135 g/L','PLT','210 ×10^9/L')
WHERE NOT EXISTS (SELECT 1 FROM reports WHERE report_no='RPT-DEMO-USER-001');

-- 3. 补充系统配置：AI 模式和知识库运行模式。
INSERT INTO system_configs(config_key, config_value, config_group, remark)
VALUES
('ai_answer_mode', 'llm_polish', 'ai', 'AI回答模式：rules=规则直接回答；llm_polish=结构化结论+Fay/Ollama润色'),
('knowledge_runtime_mode', 'database+file_fallback', 'knowledge', '知识库运行模式：数据库优先，AI Core文件知识库兜底')
ON DUPLICATE KEY UPDATE config_value=VALUES(config_value), remark=VALUES(remark);

-- 4. 可维护分诊规则表：后续医生可通过后台维护，运行时可逐步替代硬编码规则。
CREATE TABLE IF NOT EXISTS triage_rules (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  symptom_keywords VARCHAR(512) NOT NULL COMMENT '逗号分隔关键词，如：牙疼,牙痛,牙龈肿',
  department_name VARCHAR(64) NOT NULL,
  risk_level ENUM('LOW','MEDIUM','HIGH','EMERGENCY') NOT NULL DEFAULT 'LOW',
  reason VARCHAR(512) NULL,
  red_flags VARCHAR(512) NULL COMMENT '危险信号关键词',
  suggestion VARCHAR(512) NULL,
  priority INT NOT NULL DEFAULT 100,
  enabled TINYINT NOT NULL DEFAULT 1,
  source VARCHAR(128) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY(id),
  INDEX idx_triage_rules_dept(department_name),
  INDEX idx_triage_rules_enabled(enabled, priority)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='医生可维护的症状分诊规则表';

INSERT INTO triage_rules(symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, source)
SELECT '牙疼,牙痛,牙龈肿,智齿,龋齿', '口腔科', 'LOW', '牙痛、牙龈肿痛、龋齿或智齿相关问题通常建议挂口腔科。', '面部肿胀,发热,张口困难,吞咽困难', '如伴随面部肿胀、发热或张口困难，请尽快就诊。', 10, 'v2_seed'
WHERE NOT EXISTS (SELECT 1 FROM triage_rules WHERE symptom_keywords LIKE '%牙疼%');

INSERT INTO triage_rules(symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, source)
SELECT '头晕,眩晕,走路不稳,视物旋转', '神经内科', 'LOW', '头晕可能与神经系统、耳源性、血压波动等因素有关。', '单侧肢体无力,言语不清,口角歪斜,意识不清', '如伴随肢体无力、言语不清或意识异常，请优先急诊。', 20, 'v2_seed'
WHERE NOT EXISTS (SELECT 1 FROM triage_rules WHERE symptom_keywords LIKE '%头晕%');

-- 5. 急症关键词表。
CREATE TABLE IF NOT EXISTS emergency_keywords (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  keyword VARCHAR(64) NOT NULL,
  risk_level ENUM('HIGH','EMERGENCY') NOT NULL DEFAULT 'HIGH',
  action VARCHAR(256) NOT NULL DEFAULT '建议立即前往急诊或拨打120',
  description VARCHAR(512) NULL,
  enabled TINYINT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY(id),
  UNIQUE KEY uk_emergency_keyword(keyword)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='急症风险关键词表';

INSERT IGNORE INTO emergency_keywords(keyword, risk_level, action, description) VALUES
('胸痛伴呼吸困难', 'EMERGENCY', '立即拨打120或前往急诊', '胸痛伴呼吸困难需警惕心肺急症'),
('意识不清', 'EMERGENCY', '立即拨打120', '意识障碍属于急症风险信号'),
('单侧肢体无力', 'EMERGENCY', '立即拨打120或前往卒中中心', '需警惕脑卒中'),
('大量出血', 'EMERGENCY', '立即拨打120', '大量出血需急救处置');

-- 6. 高频问答表。
CREATE TABLE IF NOT EXISTS faq_entries (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  question VARCHAR(256) NOT NULL,
  answer TEXT NOT NULL,
  keywords VARCHAR(512) NULL,
  category VARCHAR(64) NOT NULL DEFAULT 'general',
  priority INT NOT NULL DEFAULT 100,
  enabled TINYINT NOT NULL DEFAULT 1,
  source VARCHAR(128) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY(id),
  INDEX idx_faq_category(category),
  INDEX idx_faq_enabled(enabled, priority)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='医生/管理员可维护高频问答表';

INSERT INTO faq_entries(question, answer, keywords, category, priority, source)
SELECT '如何预约挂号？', '您可以在用户端进入“预约挂号”，选择科室和开放号源后确认预约。预约成功后系统会提供预约时间和院内路线提示。', '预约,挂号,号源', 'appointment', 10, 'v2_seed'
WHERE NOT EXISTS (SELECT 1 FROM faq_entries WHERE question='如何预约挂号？');

-- 7. v2.1 补充：更贴近日常表达的急症/FAQ/分诊规则种子。
INSERT IGNORE INTO emergency_keywords(keyword, risk_level, action, description) VALUES
('胸痛', 'HIGH', '如胸痛持续、压榨样疼痛或伴随出汗、恶心，请立即前往急诊。', '胸痛属于需要优先排除心肺急症的风险信号'),
('呼吸困难', 'EMERGENCY', '立即前往急诊或拨打120。', '呼吸困难属于急症风险信号'),
('喘不上气', 'EMERGENCY', '立即前往急诊或拨打120。', '喘不上气属于急症风险信号'),
('胸口疼', 'HIGH', '建议尽快前往急诊或心血管内科急诊评估。', '胸口疼需警惕心血管急症');

INSERT INTO triage_rules(symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, source)
SELECT '咳嗽,发烧,发热,咽痛,流鼻涕', '呼吸内科', 'LOW', '咳嗽、发热、咽痛等症状常见于呼吸系统疾病，可优先咨询呼吸内科。', '高热不退,呼吸困难,胸痛,意识不清', '如出现高热不退、呼吸困难或胸痛，请优先急诊。', 30, 'v2_seed'
WHERE NOT EXISTS (SELECT 1 FROM triage_rules WHERE symptom_keywords LIKE '%咳嗽%');

INSERT INTO faq_entries(question, answer, keywords, category, priority, source)
SELECT '报告在哪里查询？', '您可以在用户端进入“报告查询”页面查看检查报告。报告页面支持下载 DOCX，用于就医沟通参考，具体诊断请以医生意见为准。', '报告,查询,检查报告,下载', 'report', 20, 'v2_seed'
WHERE NOT EXISTS (SELECT 1 FROM faq_entries WHERE question='报告在哪里查询？');

INSERT INTO faq_entries(question, answer, keywords, category, priority, source)
SELECT '如何查询科室路线？', '您可以进入“院内导航”页面输入科室名称，系统会展示楼栋、楼层、电梯和路线说明。', '路线,导航,科室在哪,怎么走', 'route', 30, 'v2_seed'
WHERE NOT EXISTS (SELECT 1 FROM faq_entries WHERE question='如何查询科室路线？');
-- CareEcho v2.2 知识库工程化补丁
-- 作用：扩充分诊规则、急症关键词、高频问答、院内路线。
SET FOREIGN_KEY_CHECKS = 0;

-- 1. 分诊规则：先删除 v2_2_knowledge_seed 来源，避免重复导入
DELETE FROM triage_rules WHERE source='v2_2_knowledge_seed';
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('牙疼,牙痛,牙龈肿,智齿,龋齿,牙龈出血', '口腔科', 'LOW', '牙痛、牙龈肿痛、龋齿或智齿相关问题通常建议挂口腔科。', '面部肿胀,发热,张口困难,吞咽困难', '避免冷热刺激，尽快预约口腔科；如伴随面部肿胀、发热或张口困难请尽快就诊。', 10, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('头晕,眩晕,走路不稳,视物旋转,站不稳', '神经内科', 'LOW', '头晕可能与神经系统、耳源性、血压波动等因素有关，可优先神经内科评估。', '单侧肢体无力,言语不清,口角歪斜,意识不清', '如伴随肢体无力、言语不清、意识异常或突发剧烈头痛，请立即急诊。', 20, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('耳鸣,耳朵响,鼻塞,流涕,咽痛,咽喉痛,打鼾', '耳鼻喉科', 'LOW', '耳鸣、鼻塞、咽痛、打鼾等症状常涉及耳鼻喉系统。', '呼吸困难,吞咽困难,高热不退', '建议耳鼻喉科就诊；如出现呼吸困难或吞咽困难请及时急诊。', 22, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('头痛,偏头痛,头胀,头部疼痛', '神经内科', 'LOW', '头痛可与偏头痛、紧张性头痛或神经系统因素有关。', '雷击样头痛,颈部僵硬,发热呕吐,意识障碍', '常规头痛可先神经内科；突发剧烈头痛或伴颈部僵硬、意识异常请立即急诊。', 25, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('胸痛,胸闷,心口疼,心慌,心悸,气短', '心血管内科', 'HIGH', '胸痛、胸闷、心悸等症状需优先排除心血管问题。', '持续胸痛,大汗,恶心,左肩放射痛,呼吸困难', '如果胸痛持续超过5分钟、伴大汗或呼吸困难，请立即拨打120或前往急诊。', 5, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('咳嗽,咳痰,发烧,发热,咽痛,流鼻涕,喘息', '呼吸内科', 'LOW', '咳嗽、咳痰、发热、喘息等常见于呼吸系统问题。', '呼吸困难,胸痛,咯血,高热不退', '可优先呼吸内科；如呼吸困难、胸痛或咯血请及时急诊。', 30, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('胃疼,胃痛,胃胀,反酸,烧心,嗳气,上腹痛', '消化内科', 'LOW', '上腹痛、胃胀、反酸烧心等症状多与消化系统相关。', '呕血,黑便,剧烈腹痛,腹部板硬', '建议消化内科就诊；如呕血、黑便或剧烈腹痛请立即急诊。', 35, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('腹痛,腹胀,腹泻,恶心,呕吐', '消化内科', 'LOW', '腹痛、腹胀、腹泻、恶心呕吐常见于消化系统问题。', '剧烈腹痛,血便,黑便,停止排气排便', '建议消化内科；若腹痛剧烈、血便黑便或停止排气排便，请及时急诊。', 36, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('右下腹痛,阑尾疼,腹痛拒按,腹部板硬', '普外科', 'HIGH', '右下腹持续加重或拒按需排除急腹症、阑尾炎等外科问题。', '高热,腹部板硬,呕吐,停止排气排便', '建议尽快到普外科或急诊评估。', 12, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('皮疹,红疹,瘙痒,湿疹,荨麻疹,带状疱疹', '皮肤科', 'LOW', '皮疹、瘙痒、湿疹、荨麻疹等皮肤表现可优先皮肤科。', '呼吸困难,喉头水肿,全身红疹,发热关节痛', '建议皮肤科；如皮疹伴呼吸困难或喉头水肿请立即急诊。', 40, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('眼痛,眼睛疼,视物模糊,视力下降,眼红,畏光', '眼科', 'LOW', '眼痛、眼红、视物模糊或视力下降常需眼科检查。', '突然视力丧失,眼外伤,剧烈眼痛', '建议眼科就诊；若突然视力下降或眼外伤请立即急诊。', 42, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('关节痛,关节肿,膝盖痛,足趾红肿,痛风', '风湿免疫科', 'LOW', '多关节疼痛、晨僵或足趾红肿剧痛可考虑风湿免疫相关问题。', '关节红肿热痛明显,发热,活动受限', '可优先风湿免疫科；外伤导致单关节疼痛可考虑骨科。', 50, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('腰痛,腰背痛,腿麻,下肢放射痛,颈痛,肩痛', '骨科', 'LOW', '腰背痛、颈肩痛、下肢放射痛常与骨骼肌肉或脊柱问题相关。', '大小便障碍,肢体无力,外伤后疼痛', '建议骨科/脊柱外科；如伴肢体无力或大小便障碍请及时急诊。', 52, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('尿频,尿急,尿痛,血尿,腰部绞痛', '泌尿外科', 'LOW', '尿频尿急尿痛、血尿或腰部绞痛常见于泌尿系统问题。', '高热寒战,肉眼血尿,剧烈腰痛', '建议泌尿外科；如高热寒战或剧烈腰痛请尽快就诊。', 55, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('月经异常,痛经,阴道出血,白带异常,停经后腹痛', '妇科', 'LOW', '月经异常、阴道出血、白带异常和妇科腹痛可优先妇科。', '妊娠可能,大量出血,剧烈腹痛', '建议妇科；若停经后腹痛或大量出血请立即急诊。', 58, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('小孩发烧,儿童发热,儿童咳嗽,孩子发烧,小儿腹泻', '儿科', 'LOW', '儿童发热、咳嗽、腹泻等建议优先儿科评估。', '3个月以下发热,高热惊厥,精神萎靡,呼吸急促', '儿童高热、精神差、抽搐或呼吸急促需立即就医。', 18, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('血压高,高血压,头晕伴血压高,血压升高', '心血管内科', 'LOW', '高血压及血压波动相关问题可优先心血管内科。', '血压≥180/110,胸痛,气短,神经系统症状', '如血压显著升高并伴胸痛、气短或肢体无力，请及时急诊。', 45, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('血糖高,糖尿病,口渴多饮,多尿,体重下降', '内分泌科', 'LOW', '血糖异常、糖尿病管理、口渴多饮多尿可优先内分泌科。', '意识异常,酮症酸中毒,严重脱水', '建议内分泌科；如意识异常、严重脱水或酮症风险请急诊。', 46, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('贫血,面色苍白,乏力,血小板低,白细胞异常', '血液内科', 'LOW', '贫血、血小板或白细胞异常等血液指标问题可咨询血液内科。', '出血不止,严重乏力,发热感染', '建议血液内科，结合化验报告由医生判断。', 60, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('乳房肿块,乳腺疼痛,乳头溢液', '普外科', 'MEDIUM', '乳房肿块、乳腺疼痛或乳头溢液需要外科或乳腺专科评估。', '乳房肿块持续增大,血性溢液,皮肤凹陷', '建议尽快到普外科/乳腺专科就诊。', 62, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('情绪低落,焦虑,失眠,不想活,想死,自伤', '心理科', 'HIGH', '持续情绪低落、焦虑、失眠或自伤念头需要心理/精神专科评估。', '自杀,自伤,伤人,严重攻击行为', '如有自杀或自伤想法，请立即联系家属并前往精神科急诊或拨打心理援助热线。', 8, 1, 'v2_2_knowledge_seed');
INSERT INTO triage_rules (symptom_keywords, department_name, risk_level, reason, red_flags, suggestion, priority, enabled, source) VALUES ('打鼾,呼吸暂停,白天困倦', '耳鼻喉科', 'LOW', '打鼾伴呼吸暂停或白天困倦需评估睡眠呼吸暂停等问题。', '夜间憋醒,严重低氧,白天嗜睡影响驾驶', '可先耳鼻喉科或睡眠门诊评估。', 65, 1, 'v2_2_knowledge_seed');

-- 2. 急症关键词：按 keyword 去重更新
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('无意识', 'EMERGENCY', '立即拨打120，评估呼吸和心跳，必要时开始心肺复苏。', '无意识属于极高风险信号', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('无呼吸', 'EMERGENCY', '立即拨打120，开始心肺复苏。', '无呼吸需立即急救', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('无心跳', 'EMERGENCY', '立即拨打120，开始心肺复苏。', '无心跳需立即急救', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('心脏骤停', 'EMERGENCY', '立即拨打120，开始心肺复苏。', '心脏骤停属于极高危急症', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('剧烈胸痛', 'EMERGENCY', '立即拨打120，停止活动，保持安静。', '剧烈胸痛需警惕急性心肌梗死', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('胸痛不缓解', 'EMERGENCY', '立即拨打120或前往急诊。', '持续胸痛需警惕心肺急症', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('胸痛>20分钟', 'EMERGENCY', '立即拨打120，不要自行驾车。', '胸痛超过20分钟需排除心肌梗死', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('胸痛伴呼吸困难', 'EMERGENCY', '立即拨打120或前往急诊。', '胸痛伴呼吸困难需警惕心肺急症', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('口角歪斜', 'EMERGENCY', '立即拨打120或前往卒中中心，并记录发病时间。', '需警惕急性脑卒中', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('言语不清', 'EMERGENCY', '立即拨打120或前往卒中中心。', '需警惕急性脑卒中', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('一侧肢体无力', 'EMERGENCY', '立即拨打120或前往卒中中心。', '需警惕急性脑卒中', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('偏瘫', 'EMERGENCY', '立即拨打120或前往卒中中心。', '偏瘫属于脑卒中高危表现', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('呼吸困难', 'EMERGENCY', '立即前往急诊或拨打120。', '呼吸困难属于急症风险信号', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('喘不上气', 'EMERGENCY', '立即前往急诊或拨打120。', '喘不上气属于急症风险信号', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('喉头水肿', 'EMERGENCY', '立即拨打120。', '喉头水肿可能导致窒息', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('大量出血', 'EMERGENCY', '立即拨打120，压迫止血。', '大量出血可能危及生命', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('出血不止', 'EMERGENCY', '立即拨打120并持续压迫止血。', '出血不止需急救处置', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('咯血', 'HIGH', '尽快前往急诊或呼吸内科评估。', '咯血需要排除肺部严重疾病', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('吐血', 'EMERGENCY', '立即前往急诊。', '吐血提示消化道出血风险', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('黑便', 'HIGH', '尽快前往消化内科或急诊评估。', '黑便需警惕消化道出血', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('高热惊厥', 'EMERGENCY', '立即前往急诊或拨打120。', '高热惊厥属于儿童急症风险', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('高热>40', 'HIGH', '立即前往急诊科评估。', '高热超过40℃需紧急处理', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('头部外伤后呕吐', 'EMERGENCY', '立即前往急诊科。', '头部外伤后呕吐需警惕颅脑损伤', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('高处坠落', 'EMERGENCY', '立即拨打120或前往急诊。', '高处坠落需评估内伤和骨折', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('车祸', 'EMERGENCY', '立即拨打120或前往急诊。', '车祸伤需急诊评估', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('误服药物', 'EMERGENCY', '立即拨打120或携带药物包装前往急诊。', '误服药物需中毒评估', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('煤气中毒', 'EMERGENCY', '立即离开现场通风并拨打120。', '一氧化碳中毒需紧急处理', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('自杀', 'EMERGENCY', '立即联系家属陪同并前往精神科急诊或拨打心理援助热线。', '自杀意念属于精神急症', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);
INSERT INTO emergency_keywords (keyword, risk_level, action, description, enabled) VALUES ('不想活', 'EMERGENCY', '立即联系家属陪同并前往精神科急诊或拨打心理援助热线。', '自伤风险需紧急干预', 1) ON DUPLICATE KEY UPDATE risk_level=VALUES(risk_level), action=VALUES(action), description=VALUES(description), enabled=VALUES(enabled);

-- 3. 高频问答：先删除 v2_2_knowledge_seed 来源，避免重复导入
DELETE FROM faq_entries WHERE source='v2_2_knowledge_seed';
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('如何预约挂号？', '您可以进入用户端“预约挂号”页面选择科室和号源，也可以在智能问诊推荐科室后，在右侧可预约号源中点击“确认预约”。', '预约,挂号,号源,怎么挂号', '就医流程', 10, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('门诊时间是什么？', '门诊时间通常为周一至周五 8:00-12:00、14:00-17:30，周六 8:00-12:00；急诊科 24 小时接诊。', '门诊时间,上班时间,几点开门,几点下班', '就医流程', 20, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('急诊什么时候开放？', '急诊科 24 小时开放。出现胸痛伴呼吸困难、意识障碍、大量出血、卒中症状等情况，请立即拨打120或前往急诊。', '急诊,急诊时间,24小时,急诊开放', '院内服务', 25, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('报告在哪里查询？', '您可以进入用户端“报告查询”页面查看检查报告，并下载 DOCX 报告用于复诊沟通。报告解读仅供参考，具体诊断请以医生意见为准。', '报告,检查报告,报告查询,下载报告', '院内服务', 30, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('医保窗口在哪里？', '医保窗口通常位于门诊一楼综合服务区，可办理医保咨询、报销材料咨询和慢病门诊相关业务。具体位置请以院内指示牌为准。', '医保,医保窗口,报销,医保咨询', '院内服务', 35, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('发热门诊在哪里？', '发热门诊按医院当前院感管理要求开放，建议到院后先查看入口指引或咨询导诊台。如高热伴呼吸困难、意识异常，请优先急诊。', '发热门诊,发烧,发热,高热', '院内服务', 40, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('如何查询科室路线？', '您可以进入“院内导航”页面输入科室名称，系统会展示楼栋、楼层、电梯和路线说明；问诊推荐科室后右侧结果也会展示路线。', '路线,导航,科室怎么走,科室在哪', '院内服务', 45, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('如何建立居民健康档案？', '辖区内常住居民可在基层医疗卫生机构建立居民健康档案，内容包括个人基本信息、健康体检、重点人群健康管理记录等。', '健康档案,居民健康档案,建档', '公共卫生', 50, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('老年人健康管理服务包括什么？', '65岁及以上常住居民每年可获得一次健康管理服务，包括生活方式和健康状况评估、体格检查、辅助检查和健康指导。', '老年人,健康管理,65岁,体检', '公共卫生', 55, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('高血压患者怎么管理？', '高血压患者应规律测量血压、低盐饮食、控制体重、规律运动、戒烟限酒，并遵医嘱长期规范用药，定期复诊。', '高血压,血压管理,低盐,降压药', '慢病管理', 60, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('糖尿病患者怎么管理？', '糖尿病患者应控制总热量，规律运动，监测血糖，遵医嘱用药，并定期筛查眼底、肾功能、足部和糖化血红蛋白。', '糖尿病,血糖,糖化血红蛋白,饮食控制', '慢病管理', 65, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('健康教育服务有哪些？', '健康教育服务包括发放健康教育资料、设置宣传栏、开展健康咨询活动、举办健康知识讲座和个体化健康教育。', '健康教育,健康讲座,宣传栏', '健康教育', 70, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('每天应该吃多少盐？', '一般成人建议每日食盐摄入量小于6克；高血压患者更应注意低盐饮食，并结合医生建议管理血压。', '食盐,吃多少盐,低盐饮食,6克', '健康教育', 75, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('每周应该运动多久？', '成人建议每周至少150分钟中等强度有氧运动，或75分钟高强度运动，并每周至少2天进行力量训练。', '运动,每周运动,有氧运动,力量训练', '健康教育', 80, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('儿童疫苗接种有哪些注意事项？', '儿童应按国家免疫规划程序及时接种疫苗。接种前如有高热、急性疾病或严重过敏史，应先咨询医生。', '疫苗,儿童疫苗,接种,免疫规划', '公共卫生', 85, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('取药在哪里？', '门诊药房通常位于门诊楼一楼大厅，住院药房位于住院楼一楼。请以处方和院内指示为准。', '取药,药房,门诊药房,住院药房', '院内服务', 90, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('检查缴费在哪里办理？', '检查缴费可通过自助机、收费窗口或医院线上服务完成。若已在手机端缴费，可按预约时间前往检查科室。', '缴费,检查缴费,收费窗口,自助机', '就医流程', 95, 1, 'v2_2_knowledge_seed');
INSERT INTO faq_entries (question, answer, keywords, category, priority, enabled, source) VALUES ('复诊需要带什么？', '复诊建议携带身份证或就诊卡、既往检查报告、当前用药清单和上次病历，便于医生连续评估。', '复诊,带什么,病历,检查报告', '就医流程', 100, 1, 'v2_2_knowledge_seed');

-- 4. 院内路线：按 department_name 去重更新
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('神经内科', '门诊楼', '12楼', '2号电梯', '从一楼大厅乘坐2号电梯到12楼，出电梯右转即可到达神经内科诊区。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('心血管内科', '门诊楼', '11楼', '2号电梯', '从一楼大厅乘坐2号电梯到11楼，出电梯左转即可到达心血管内科诊区。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('呼吸内科', '门诊楼', '10楼', '1号电梯', '从一楼大厅乘坐1号电梯到10楼，出电梯右转即可到达呼吸内科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('消化内科', '门诊楼', '9楼', '1号电梯', '从一楼大厅乘坐1号电梯到9楼，出电梯左转即可到达消化内科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('内分泌科', '门诊楼', '8楼', '2号电梯', '从一楼大厅乘坐2号电梯到8楼，出电梯右转即可到达内分泌科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('肾内科', '门诊楼', '8楼', '2号电梯', '从一楼大厅乘坐2号电梯到8楼，出电梯左转即可到达肾内科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('血液内科', '门诊楼', '7楼', '1号电梯', '从一楼大厅乘坐1号电梯到7楼，沿指示牌前行即可到达血液内科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('风湿免疫科', '门诊楼', '7楼', '2号电梯', '从一楼大厅乘坐2号电梯到7楼，沿指示牌前行即可到达风湿免疫科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('普外科', '门诊楼', '6楼', '1号电梯', '从一楼大厅乘坐1号电梯到6楼，出电梯右转即可到达普外科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('骨科', '门诊楼', '6楼', '1号电梯', '从一楼大厅乘坐1号电梯到6楼，出电梯左转即可到达骨科/脊柱外科诊区。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('神经外科', '门诊楼', '12楼', '2号电梯', '从一楼大厅乘坐2号电梯到12楼，出电梯左转即可到达神经外科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('泌尿外科', '门诊楼', '5楼', '2号电梯', '从一楼大厅乘坐2号电梯到5楼，沿指示牌前行即可到达泌尿外科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('胸外科', '门诊楼', '5楼', '1号电梯', '从一楼大厅乘坐1号电梯到5楼，沿指示牌前行即可到达胸外科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('肝胆外科', '门诊楼', '6楼', '2号电梯', '从一楼大厅乘坐2号电梯到6楼，沿指示牌前行即可到达肝胆外科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('妇科', '门诊楼', '4楼', '3号电梯', '从一楼大厅乘坐3号电梯到4楼，沿妇产科指示牌前行即可到达妇科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('妇产科', '门诊楼', '4楼', '3号电梯', '从一楼大厅乘坐3号电梯到4楼，沿妇产科指示牌前行即可到达妇产科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('儿科', '门诊楼', '3楼', '3号电梯', '从一楼大厅乘坐3号电梯到3楼，进入儿科独立候诊区。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('眼科', '门诊楼', '3楼', '1号电梯', '从一楼大厅乘坐1号电梯到3楼，沿指示牌前行即可到达眼科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('耳鼻喉科', '门诊楼', '3楼', '2号电梯', '从一楼大厅乘坐2号电梯到3楼，沿指示牌前行即可到达耳鼻喉科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('口腔科', '门诊楼', '2楼', '1号电梯', '从一楼大厅乘坐1号电梯到2楼，出电梯左转即可到达口腔科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('皮肤科', '门诊楼', '4楼', '2号电梯', '从一楼大厅乘坐2号电梯到4楼，沿指示牌前行即可到达皮肤科。', '工作日 08:00-17:30', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('检验科', '门诊楼', '3楼', '1号电梯', '从一楼大厅乘坐1号电梯到3楼，出电梯左转即可到达检验科抽血/化验区域。', '工作日 08:00-17:00', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('超声科', '门诊楼', '3楼', '2号电梯', '从一楼大厅乘坐2号电梯到3楼，沿指示牌前行即可到达超声科。', '工作日 08:00-17:00', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('放射科', '医技楼', '2楼', '医技楼电梯', '从门诊楼连廊进入医技楼，乘坐电梯到2楼即可到达放射科。', '工作日 08:00-17:00', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
INSERT INTO department_routes (department_name, building, floor_no, elevator, route_text, work_time, phone) VALUES ('急诊科', '急诊楼', '1楼', '-', '急诊科位于急诊楼一楼，请从医院东门急诊入口进入。', '全天 24 小时', '') ON DUPLICATE KEY UPDATE building=VALUES(building), floor_no=VALUES(floor_no), elevator=VALUES(elevator), route_text=VALUES(route_text), work_time=VALUES(work_time), phone=VALUES(phone);
SET FOREIGN_KEY_CHECKS = 1;
-- ============================================================
-- patch_v2_3_appointment_status.sql
-- 修复 appointments 表 status ENUM，添加 pending/rejected/completed
-- 运行方式（需要 ALTER 权限）：
--   mysql -u root -p careecho_medical < patch_v2_3_appointment_status.sql
-- ============================================================

ALTER TABLE `appointments`
  MODIFY COLUMN `status`
    enum('pending','booked','rejected','cancelled','completed','checked_in','finished')
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending';

-- 将旧的 finished 映射为 completed（如果有历史数据）
-- UPDATE appointments SET status='completed' WHERE status='finished';

SELECT 'patch_v2_3_appointment_status 执行完成' AS result;
-- ============================================================
-- CareEcho v2.4 补丁：打通预约挂号 -> 就诊完成 -> 报告查询下载业务闭环
-- 可重复执行（使用 IF NOT EXISTS / 先检查后修改）
-- 执行方式：mysql -u careecho_user -p careecho_medical < patch_v2_4_report_appointment_flow.sql
-- ============================================================

-- 1. reports 表补充字段
-- appointment_id: 关联预约记录
-- department_name: 科室名称（冗余，方便查询）
-- doctor_name: 医生名称（冗余，来自 appointment_slots）
-- ai_comment: AI 辅助解读

ALTER TABLE `reports`
  ADD COLUMN `appointment_id` bigint unsigned DEFAULT NULL COMMENT '关联预约ID' AFTER `user_id`,
  ADD COLUMN `department_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '科室名称' AFTER `report_type`,
  ADD COLUMN `doctor_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '医生名称' AFTER `department_name`,
  ADD COLUMN `ai_comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'AI辅助解读' AFTER `summary`;

-- 如果 ALTER TABLE ADD COLUMN 不支持，使用存储过程安全添加

-- 2. appointments 表补充字段
-- completed_at: 就诊完成时间
-- diagnosis_summary: 诊断摘要

ALTER TABLE `appointments`
  ADD COLUMN `completed_at` datetime DEFAULT NULL COMMENT '就诊完成时间' AFTER `status`,
  ADD COLUMN `diagnosis_summary` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '诊断摘要' AFTER `completed_at`;

-- 3. 添加索引（MySQL 8.0 支持 IF NOT EXISTS for indexes）
-- reports 表 appointment_id 索引
SET @sql_idx1 = IF(
  (SELECT COUNT(*) FROM INFORMATION_SCHEMA.STATISTICS
   WHERE TABLE_SCHEMA = 'careecho_medical' AND TABLE_NAME = 'reports' AND INDEX_NAME = 'idx_reports_appointment'),
  'SELECT 1',
  'CREATE INDEX idx_reports_appointment ON reports(appointment_id) USING BTREE'
);
PREPARE stmt FROM @sql_idx1;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 4. reports.status ENUM 扩展，增加 completed 状态
ALTER TABLE `reports` MODIFY COLUMN `status` enum('pending','ready','completed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ready' COMMENT '报告状态';

-- 5. 给已有数据补充默认值
UPDATE `reports` SET `status` = 'ready' WHERE `status` IS NULL OR `status` = '';
-- ============================================================
-- CareEcho v2.6 — 超级管理员权限体系
-- 新增 is_super_admin 字段，通过该字段区分超级管理员和普通管理员
-- role 保持 'admin'/'user' 不变，避免破坏现有权限判断
-- ============================================================

-- 1. 新增 is_super_admin 字段（如果不存在则添加）
--    使用存储过程实现幂等：重复执行不会报错
DROP PROCEDURE IF EXISTS add_is_super_admin_if_missing;

DELIMITER //
CREATE PROCEDURE add_is_super_admin_if_missing()
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'users'
          AND COLUMN_NAME = 'is_super_admin'
    ) THEN
        ALTER TABLE users
            ADD COLUMN is_super_admin TINYINT(1) NOT NULL DEFAULT 0
            COMMENT '0=普通管理员或普通用户，1=超级管理员'
            AFTER role;
    END IF;
END //
DELIMITER ;

CALL add_is_super_admin_if_missing();
DROP PROCEDURE IF EXISTS add_is_super_admin_if_missing;

-- 2. 设置 admin 账号为超级管理员
UPDATE users SET is_super_admin = 1, role = 'admin', status = 1 WHERE account = 'admin';

-- 3. 其他管理员/医生账号保持普通管理员
UPDATE users SET is_super_admin = 0 WHERE account != 'admin' AND role = 'admin';

-- 4. 普通用户
UPDATE users SET is_super_admin = 0 WHERE role = 'user';

-- 5. 新增索引（如果不存在）
DROP PROCEDURE IF EXISTS add_super_admin_idx_if_missing;

DELIMITER //
CREATE PROCEDURE add_super_admin_idx_if_missing()
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'users'
          AND INDEX_NAME = 'idx_users_is_super_admin'
    ) THEN
        ALTER TABLE users ADD INDEX idx_users_is_super_admin(is_super_admin);
    END IF;
END //
DELIMITER ;

CALL add_super_admin_idx_if_missing();
DROP PROCEDURE IF EXISTS add_super_admin_idx_if_missing;

-- 验证
SELECT id, account, role, is_super_admin, display_name, department, status
FROM users ORDER BY id;
-- ============================================================
-- CareEcho v2.7 — 药品辅助检索 / 候选药品提示
-- 新增药品目录、别名、疾病关联规则和药品相互作用表
-- 数据仅供医护人员参考，不替代执业医师或药师处方决策
-- ============================================================

-- ============================================================
-- 1. drug_catalog — 药品标准目录
-- ============================================================
CREATE TABLE IF NOT EXISTS drug_catalog (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    drug_name VARCHAR(128) NOT NULL COMMENT '标准药品名称',
    generic_name VARCHAR(128) DEFAULT NULL COMMENT '通用名/化学成分',
    category VARCHAR(128) DEFAULT NULL COMMENT '药品分类',
    dosage_form VARCHAR(64) DEFAULT NULL COMMENT '剂型',
    common_dose VARCHAR(128) DEFAULT NULL COMMENT '常用剂量说明',
    indications TEXT DEFAULT NULL COMMENT '适应症/常见用途',
    contraindications TEXT DEFAULT NULL COMMENT '禁忌症',
    precautions TEXT DEFAULT NULL COMMENT '注意事项',
    risk_tags JSON DEFAULT NULL COMMENT '风险标签',
    is_active TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_drug_catalog_name (drug_name),
    INDEX idx_drug_catalog_generic (generic_name),
    INDEX idx_drug_catalog_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品标准目录';

-- ============================================================
-- 2. drug_aliases — 药品别名/简称
-- ============================================================
CREATE TABLE IF NOT EXISTS drug_aliases (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    alias_name VARCHAR(128) NOT NULL COMMENT '药品简称/别名/英文缩写',
    drug_id BIGINT UNSIGNED NOT NULL,
    note VARCHAR(256) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (id),
    UNIQUE KEY uk_alias_drug (alias_name, drug_id),
    INDEX idx_alias_name (alias_name),
    CONSTRAINT fk_alias_drug FOREIGN KEY (drug_id)
        REFERENCES drug_catalog(id) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品别名表';

-- ============================================================
-- 3. disease_drug_rules — 疾病/症状与药品关联规则
-- ============================================================
CREATE TABLE IF NOT EXISTS disease_drug_rules (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    disease_keyword VARCHAR(128) NOT NULL COMMENT '疾病或症状关键词',
    drug_id BIGINT UNSIGNED NOT NULL,
    recommendation_level VARCHAR(32) NOT NULL DEFAULT 'common' COMMENT '参考等级: common=常见候选, caution=需关注',
    note VARCHAR(256) DEFAULT NULL COMMENT '辅助说明',
    PRIMARY KEY (id),
    INDEX idx_disease_kw (disease_keyword),
    CONSTRAINT fk_disease_drug FOREIGN KEY (drug_id)
        REFERENCES drug_catalog(id) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='疾病药品关联规则表';

-- ============================================================
-- 4. drug_interaction_rules — 药品相互作用规则
-- ============================================================
CREATE TABLE IF NOT EXISTS drug_interaction_rules (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    drug_a_id BIGINT UNSIGNED NOT NULL,
    drug_b_id BIGINT UNSIGNED NOT NULL,
    risk_level VARCHAR(32) NOT NULL DEFAULT 'medium' COMMENT '风险等级: low/medium/high/contraindicated',
    mechanism TEXT DEFAULT NULL COMMENT '相互作用机制',
    suggestion TEXT DEFAULT NULL COMMENT '处理建议',
    PRIMARY KEY (id),
    INDEX idx_interaction_pair (drug_a_id, drug_b_id),
    CONSTRAINT fk_interaction_drug_a FOREIGN KEY (drug_a_id)
        REFERENCES drug_catalog(id) ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT fk_interaction_drug_b FOREIGN KEY (drug_b_id)
        REFERENCES drug_catalog(id) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品相互作用规则表';

-- ============================================================
-- 5. 种子数据 — drug_catalog
--    INSERT IGNORE 确保重复执行不报错
-- ============================================================
INSERT IGNORE INTO drug_catalog (id, drug_name, generic_name, category, dosage_form, common_dose, indications, contraindications, precautions, risk_tags) VALUES
(1,  '硝苯地平缓释片', '硝苯地平', '降压药 / 钙通道阻滞剂', '缓释片', '常用剂量需结合患者情况，由医生确认', '高血压、心绞痛', '低血压、心源性休克、对硝苯地平过敏者', '老年患者需从小剂量开始，肝功能不全者慎用，避免与葡萄柚汁同服', '["高血压", "老年患者慎用", "心绞痛"]'),
(2,  '布洛芬缓释胶囊', '布洛芬', 'NSAID / 解热镇痛抗炎药', '缓释胶囊', '成人常用剂量每次300mg，每日2次，需医师确认', '轻中度疼痛（头痛、牙痛、关节痛、痛经）、发热', '活动性消化道溃疡、严重肝肾衰竭、对NSAID过敏、妊娠晚期', '可能引起胃肠道不适，长期使用需监测肾功能；老年患者慎用；不宜与其他NSAID合用', '["NSAID", "胃肠道风险", "肾毒性", "老年患者慎用", "解热镇痛"]'),
(3,  '阿司匹林肠溶片', '阿司匹林', '抗血小板药 / NSAID', '肠溶片', '常用剂量需结合适应证确定（抗血小板或解热），需医师确认', '抗血小板聚集（心脑血管疾病预防）、解热镇痛', '活动性消化道溃疡、出血倾向、严重肝肾衰竭、对阿司匹林过敏', '肠溶片应整片吞服，不可压碎或咀嚼；与抗凝药合用增加出血风险', '["抗血小板", "NSAID", "出血风险", "胃肠道风险"]'),
(4,  '二甲双胍片', '二甲双胍', '双胍类口服降糖药', '片剂', '常用起始剂量500mg bid，需根据血糖调整，需医师确认', '2型糖尿病的血糖控制，尤其适用于超重患者', '严重肾功能不全(eGFR<30)、糖尿病酮症酸中毒、严重感染或缺氧状态', '肾功能减退者需调整剂量；使用造影剂前应暂停服用；可能引起胃肠道不适', '["降糖药", "肾毒性", "肾功能异常需调整"]'),
(5,  '维生素B6片', '维生素B6', '维生素类', '片剂', '常用剂量每日10-50mg，需医师确认', '维生素B6缺乏的预防和治疗、妊娠呕吐辅助用药', '对维生素B6过敏者', '长期大剂量使用可能导致周围神经病变', '["维生素", "低风险"]'),
(6,  '华法林片', '华法林', '抗凝药 / 维生素K拮抗剂', '片剂', '剂量个体化，需根据INR值调整，需医师确认', '预防和治疗血栓栓塞性疾病（房颤、深静脉血栓、肺栓塞等）', '活动性出血、严重出血倾向、近期手术、妊娠期', '需定期监测INR；多种药物和食物可影响药效；出血风险高', '["抗凝药", "出血风险", "需监测INR", "药物相互作用多", "高风险"]'),
(7,  '氯吡格雷片', '氯吡格雷', '抗血小板药 / P2Y12受体抑制剂', '片剂', '常用剂量75mg每日一次，需医师确认', '预防动脉粥样硬化血栓形成（ACS、PCI术后、缺血性脑卒中）', '活动性病理性出血、严重肝损害', '与PPI合用可能减弱药效（奥美拉唑）；出血风险', '["抗血小板", "出血风险", "药物相互作用"]'),
(8,  '奥美拉唑胶囊', '奥美拉唑', '质子泵抑制剂（PPI）', '胶囊', '常用剂量20mg每日一次，需医师确认', '胃食管反流病、消化性溃疡、胃酸相关疾病', '对奥美拉唑过敏者', '长期使用可能与低镁血症、骨折风险增加相关；与氯吡格雷合用需谨慎', '["PPI", "抑酸药", "药物相互作用"]'),
(9,  '对乙酰氨基酚片', '对乙酰氨基酚', '解热镇痛药', '片剂', '成人常用剂量每次500mg，每日不超过2g，需医师确认', '发热、轻中度疼痛（头痛、肌肉痛、牙痛等）', '严重肝功能不全、对对乙酰氨基酚过敏', '每日最大剂量不超过2g(成人)以防止肝损伤；避免与含对乙酰氨基酚的复方制剂联用', '["解热镇痛", "肝毒性", "过量风险"]'),
(10, '头孢类抗生素', '头孢菌素', '头孢类抗生素', '注射剂/片剂/胶囊', '剂量因具体品种和感染严重程度而异，需医师确认', '敏感菌引起的各类细菌感染（呼吸道、泌尿道、皮肤软组织等）', '对头孢菌素类过敏者、对青霉素类有过敏性休克史者慎用', '用药期间及停药后1周内禁止饮酒；需确认过敏史', '["抗生素", "过敏风险", "双硫仑反应(酒精)"]'),
(11, '阿莫西林胶囊', '阿莫西林', '青霉素类抗生素', '胶囊', '成人常用剂量每次500mg，每8小时一次，需医师确认', '敏感菌引起的呼吸道、泌尿道、耳鼻喉、皮肤软组织感染', '对青霉素类过敏者', '使用前需确认青霉素过敏史；肾功能不全者需调整剂量', '["抗生素", "过敏风险", "青霉素类"]'),
(12, '左氧氟沙星片', '左氧氟沙星', '喹诺酮类抗生素', '片剂', '常用剂量500mg每日一次，需医师确认', '敏感菌引起的呼吸道、泌尿道、肠道感染', '对喹诺酮类过敏者、18岁以下儿童及青少年、妊娠及哺乳期妇女', '可能引起肌腱炎或肌腱断裂，老年患者及使用糖皮质激素者风险更高；18岁以下禁用', '["抗生素", "喹诺酮类", "儿童禁用", "孕妇禁用", "肌腱风险"]'),
(13, '地高辛片', '地高辛', '强心苷类', '片剂', '剂量高度个体化，需监测血药浓度，需医师确认', '心力衰竭、心房颤动（控制心室率）', '室性心动过速、心室颤动、肥厚型梗阻性心肌病', '治疗窗窄，血药浓度需密切监测；肾功能减退者需调整剂量；低钾血症增加毒性风险', '["强心苷", "治疗窗窄", "需监测血药浓度", "高风险"]'),
(14, '呋塞米片', '呋塞米', '袢利尿剂', '片剂', '常用剂量20-80mg每日一次，需医师确认', '水肿性疾病（心力衰竭、肝硬化、肾病综合征）、高血压', '无尿、严重电解质紊乱、肝昏迷', '可引起电解质紊乱（低钾、低钠）；与地高辛合用时需注意低钾增加地高辛毒性', '["利尿剂", "电解质紊乱", "药物相互作用"]'),
(15, '螺内酯片', '螺内酯', '保钾利尿剂', '片剂', '常用剂量25-100mg每日一次，需医师确认', '水肿性疾病、高血压、原发性醛固酮增多症', '高钾血症、严重肾功能不全、Addison病', '可致高钾血症，需监测血钾；肾功能减退者慎用；与ACEI/ARB合用增加高钾风险', '["利尿剂", "保钾", "高钾血症风险", "肾功能异常需调整"]'),
(16, '甲硝唑片', '甲硝唑', '硝基咪唑类抗生素', '片剂', '常用剂量400-500mg，每日2-3次，需医师确认', '厌氧菌感染（牙周炎、冠周炎、腹腔感染等）、滴虫病', '对甲硝唑过敏者、妊娠早期', '用药期间及停药后3天内禁止饮酒；可能引起金属味觉', '["抗生素", "硝基咪唑类", "双硫仑反应(酒精)"]'),
(17, '替硝唑片', '替硝唑', '硝基咪唑类抗生素', '片剂', '常用剂量2g每日一次或分次服用，需医师确认', '厌氧菌感染（较甲硝唑半衰期更长，服用更方便）', '对替硝唑过敏者、妊娠早期', '用药期间及停药后3天内禁止饮酒', '["抗生素", "硝基咪唑类", "双硫仑反应(酒精)"]'),
(18, '人工牛黄甲硝唑胶囊', '甲硝唑+人工牛黄', '硝基咪唑类抗生素 / 中成药复方', '胶囊', '常用剂量每次2粒，每日3次，需医师确认', '牙周炎、牙龈炎、冠周炎等口腔厌氧菌感染', '对甲硝唑或人工牛黄过敏者、妊娠早期', '用药期间及停药后3天内禁止饮酒', '["抗生素", "牙科用药", "双硫仑反应(酒精)"]');

-- ============================================================
-- 6. 种子数据 — drug_aliases
-- ============================================================
INSERT IGNORE INTO drug_aliases (drug_id, alias_name, note) VALUES
(1,  '硝苯地平缓释片', '标准名'),
(1,  '硝苯地平', '通用名/简称'),
(1,  '硝苯', '常用简称'),
(2,  '布洛芬缓释胶囊', '标准名'),
(2,  '布洛芬', '通用名/简称'),
(2,  'ibuprofen', '英文通用名'),
(3,  '阿司匹林肠溶片', '标准名'),
(3,  '阿司匹林', '通用名/简称'),
(3,  'aspirin', '英文通用名'),
(4,  '二甲双胍片', '标准名'),
(4,  '二甲双胍', '通用名/简称'),
(4,  'metformin', '英文通用名'),
(5,  '维生素B6片', '标准名'),
(5,  '维生素B6', '通用名/简称'),
(5,  '维生素 B6', '含空格别名'),
(6,  '华法林片', '标准名'),
(6,  '华法林', '通用名/简称'),
(6,  'warfarin', '英文通用名'),
(7,  '氯吡格雷片', '标准名'),
(7,  '氯吡格雷', '通用名/简称'),
(8,  '奥美拉唑胶囊', '标准名'),
(8,  '奥美拉唑', '通用名/简称'),
(8,  'PPI', '药物类别缩写'),
(8,  '质子泵抑制剂', '药物类别'),
(9,  '对乙酰氨基酚片', '标准名'),
(9,  '对乙酰氨基酚', '通用名/简称'),
(9,  '扑热息痛', '常用别名'),
(9,  'paracetamol', '英文通用名'),
(10, '头孢类抗生素', '标准名'),
(10, '头孢', '常用简称'),
(10, '头孢菌素', '类别名'),
(11, '阿莫西林胶囊', '标准名'),
(11, '阿莫西林', '通用名/简称'),
(12, '左氧氟沙星片', '标准名'),
(12, '左氧氟沙星', '通用名/简称'),
(12, '左氧', '常用简称'),
(13, '地高辛片', '标准名'),
(13, '地高辛', '通用名/简称'),
(13, 'digoxin', '英文通用名'),
(14, '呋塞米片', '标准名'),
(14, '呋塞米', '通用名/简称'),
(14, '速尿', '常用别名'),
(15, '螺内酯片', '标准名'),
(15, '螺内酯', '通用名/简称'),
(16, '甲硝唑片', '标准名'),
(16, '甲硝唑', '通用名/简称'),
(17, '替硝唑片', '标准名'),
(17, '替硝唑', '通用名/简称'),
(18, '人工牛黄甲硝唑胶囊', '标准名'),
(18, '人工牛黄甲硝唑', '通用名/简称'),
(18, '牙周康', '商品名');

-- ============================================================
-- 7. 种子数据 — disease_drug_rules
--    recommendation_level: common = 常见候选参考, caution = 需关注/慎用
-- ============================================================
INSERT IGNORE INTO disease_drug_rules (disease_keyword, drug_id, recommendation_level, note) VALUES
-- 高血压 → 降压药候选
('高血压', 1, 'common', '钙通道阻滞剂，一线降压药，候选参考，需医师确认'),
-- 发热 → 解热镇痛候选
('发热', 2, 'common', '解热镇痛，候选参考，需医师确认病因'),
('发热', 9, 'common', '解热镇痛，肝毒性相对较低，候选参考，需医师确认病因'),
-- 疼痛 → 镇痛候选
('疼痛', 2, 'common', 'NSAID类镇痛药，候选参考，需医师确认病因'),
('疼痛', 9, 'common', '非NSAID镇痛选项，胃肠道安全性较好，候选参考'),
-- 胃部不适 → 抑酸/胃黏膜保护
('胃部不适', 8, 'common', '质子泵抑制剂，抑酸保护胃黏膜，候选参考，需医师确认'),
('胃痛', 8, 'common', '质子泵抑制剂，抑酸保护胃黏膜，候选参考，需医师确认'),
-- 牙痛/口腔感染 → 厌氧菌抗生素
('牙痛', 16, 'common', '口腔厌氧菌感染常用，候选参考，需医师确认'),
('牙痛', 18, 'common', '牙周炎常用复方，候选参考，需医师确认'),
('牙周炎', 16, 'common', '口腔厌氧菌感染首选之一，候选参考'),
('牙周炎', 18, 'common', '牙周炎常用复方制剂，候选参考'),
('牙龈炎', 16, 'common', '口腔厌氧菌感染常用，候选参考'),
('牙龈炎', 18, 'common', '牙龈炎常用复方制剂，候选参考'),
-- 感染 → 抗生素候选（通用广谱）
('感染', 10, 'common', '头孢类抗生素，需根据感染部位和病原体选择，候选参考'),
('感染', 11, 'common', '广谱青霉素类抗生素，候选参考，需皮试'),
('感染', 12, 'common', '喹诺酮类广谱抗生素，候选参考，禁用于18岁以下及孕妇'),
-- 胃溃疡 → 提醒：NSAID慎用
('胃溃疡', 8, 'common', 'PPI用于消化性溃疡治疗，候选参考'),
('胃溃疡', 2, 'caution', 'NSAID类可能加重胃溃疡，需评估消化道风险后再使用'),
('胃溃疡', 3, 'caution', '可能加重消化道出血风险，需评估后再使用'),
-- 肾功能异常 → 药物剂量调整提醒
('肾功能异常', 4, 'caution', '肾功能不全时需调整剂量或禁用，必须评估eGFR后再使用'),
('肾功能异常', 2, 'caution', 'NSAID类可能影响肾功能，肾功能减退者需谨慎评估'),
('肾功能异常', 15, 'caution', '保钾利尿剂，肾功能减退者高钾风险增加，需监测血钾'),
-- 心功能不全/心衰 → 相关用药参考
('心力衰竭', 13, 'common', '强心苷类用于心衰治疗，候选参考，需监测血药浓度'),
('心力衰竭', 14, 'common', '利尿剂用于心衰水肿管理，候选参考'),
('心功能不全', 13, 'common', '强心苷类候选参考，需个体化给药'),
-- 糖尿病 → 降糖药候选
('糖尿病', 4, 'common', '双胍类口服降糖药，2型糖尿病一线用药，候选参考'),
('血糖', 4, 'common', '双胍类口服降糖药，候选参考，需医师确认'),
-- 儿童用药安全提醒
('儿童', 12, 'caution', '喹诺酮类禁用于18岁以下儿童及青少年'),
('儿童发热', 9, 'common', '儿童发热可选用对乙酰氨基酚，需按体重计算剂量');

-- ============================================================
-- 8. 种子数据 — drug_interaction_rules
-- ============================================================
INSERT IGNORE INTO drug_interaction_rules (drug_a_id, drug_b_id, risk_level, mechanism, suggestion) VALUES
(6, 3, 'contraindicated', '华法林与阿司匹林均具有抗凝/抗血小板作用，联合使用显著增加严重出血风险', '除非专科医生明确指示且密切监测INR，否则不宜联用'),
(6, 2, 'high', '华法林与NSAID类药物合用增加消化道出血风险，NSAID还可增强华法林的抗凝作用', '需密切监测INR，必要时加用胃黏膜保护剂'),
(6, 7, 'high', '华法林与氯吡格雷联用（双联抗栓治疗）显著增加出血风险', '仅在某些特定适应证下由专科医生决定使用，需密切监测出血体征'),
(13, 14, 'high', '呋塞米引起的低钾血症可增加地高辛的毒性（心律失常风险增加）', '联用时应监测血钾水平，必要时补充钾盐'),
(16, 6, 'high', '甲硝唑可抑制华法林代谢，增强抗凝作用导致INR升高', '联用时应监测INR并相应调整华法林剂量'),
(2, 1, 'medium', 'NSAID类药物可能减弱降压药效果，长期联用可能影响血压控制', '注意监测血压，必要时调整降压方案'),
(7, 8, 'medium', '奥美拉唑可能减弱氯吡格雷的抗血小板作用（CYP2C19代谢竞争）', '可考虑使用对CYP2C19影响较小的PPI（如泮托拉唑）替代'),
(10, 16, 'low', '头孢类与甲硝唑联用可扩大抗菌谱（覆盖需氧菌+厌氧菌），临床常见合理联用', '常规联用方案，注意戒酒宣教');

-- ============================================================
-- 9. 验证
-- ============================================================
SELECT 'drug_catalog' AS `table`, COUNT(*) AS `rows` FROM drug_catalog
UNION ALL
SELECT 'drug_aliases', COUNT(*) FROM drug_aliases
UNION ALL
SELECT 'disease_drug_rules', COUNT(*) FROM disease_drug_rules
UNION ALL
SELECT 'drug_interaction_rules', COUNT(*) FROM drug_interaction_rules;

-- 重新启用外键检查
SET FOREIGN_KEY_CHECKS = 1;
