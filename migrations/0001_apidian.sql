SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS `administrators` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `identification_number` varchar(191) NOT NULL,
  `dv` char(1) DEFAULT NULL,
  `name` varchar(191) NOT NULL,
  `address` varchar(191) DEFAULT NULL,
  `phone` varchar(191) DEFAULT NULL,
  `email` varchar(191) NOT NULL,
  `contact_name` varchar(191) DEFAULT NULL,
  `password` varchar(191) DEFAULT NULL,
  `plan` varchar(191) DEFAULT NULL,
  `state` tinyint(1) NOT NULL DEFAULT 1,
  `observation` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `administrators_identification_number_unique` (`identification_number`),
  UNIQUE KEY `administrators_email_unique` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `certificates` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `password` varchar(191) NOT NULL,
  `expiration_date` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `certificates_company_id_foreign` (`company_id`),
  CONSTRAINT `certificates_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `companies` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `identification_number` varchar(191) NOT NULL,
  `dv` char(1) DEFAULT NULL,
  `language_id` bigint(20) unsigned NOT NULL,
  `tax_id` bigint(20) unsigned NOT NULL,
  `type_environment_id` bigint(20) unsigned NOT NULL,
  `payroll_type_environment_id` bigint(20) unsigned NOT NULL,
  `eqdocs_type_environment_id` bigint(20) unsigned NOT NULL,
  `support_document_type_environment_id` bigint(20) unsigned DEFAULT NULL,
  `event_type_environment_id` bigint(20) unsigned DEFAULT NULL,
  `type_operation_id` bigint(20) unsigned NOT NULL,
  `type_document_identification_id` bigint(20) unsigned NOT NULL,
  `country_id` bigint(20) unsigned NOT NULL,
  `type_currency_id` bigint(20) unsigned NOT NULL,
  `type_organization_id` bigint(20) unsigned NOT NULL,
  `type_regime_id` bigint(20) unsigned NOT NULL,
  `type_liability_id` bigint(20) unsigned NOT NULL,
  `type_liability_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`type_liability_ids`)),
  `municipality_id` bigint(20) unsigned NOT NULL,
  `merchant_registration` varchar(191) NOT NULL,
  `address` varchar(191) NOT NULL,
  `phone` varchar(191) NOT NULL,
  `storage_mode` varchar(10) DEFAULT NULL,
  `password` varchar(191) DEFAULT NULL,
  `newpassword` varchar(191) DEFAULT NULL,
  `type_plan_id` bigint(20) unsigned NOT NULL,
  `type_plan2_id` bigint(20) unsigned NOT NULL,
  `type_plan3_id` bigint(20) unsigned NOT NULL,
  `type_plan4_id` bigint(20) unsigned NOT NULL,
  `absolut_plan_documents` bigint(20) DEFAULT 0,
  `start_plan_date` datetime DEFAULT NULL,
  `start_plan_date2` datetime DEFAULT NULL,
  `start_plan_date3` datetime DEFAULT NULL,
  `start_plan_date4` datetime DEFAULT NULL,
  `absolut_start_plan_date` datetime DEFAULT NULL,
  `state` tinyint(1) NOT NULL DEFAULT 1,
  `graphic_representation_template` int(11) NOT NULL DEFAULT 2,
  `allow_seller_login` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `companies_identification_number_unique` (`identification_number`),
  KEY `companies_user_id_foreign` (`user_id`),
  KEY `companies_language_id_foreign` (`language_id`),
  KEY `companies_tax_id_foreign` (`tax_id`),
  KEY `companies_type_environment_id_foreign` (`type_environment_id`),
  KEY `companies_type_operation_id_foreign` (`type_operation_id`),
  KEY `companies_type_document_identification_id_foreign` (`type_document_identification_id`),
  KEY `companies_country_id_foreign` (`country_id`),
  KEY `companies_type_currency_id_foreign` (`type_currency_id`),
  KEY `companies_type_organization_id_foreign` (`type_organization_id`),
  KEY `companies_type_regime_id_foreign` (`type_regime_id`),
  KEY `companies_type_liability_id_foreign` (`type_liability_id`),
  KEY `companies_municipality_id_foreign` (`municipality_id`),
  KEY `companies_payroll_type_environment_id_foreign` (`payroll_type_environment_id`),
  KEY `companies_type_plan_id_foreign` (`type_plan_id`),
  KEY `companies_type_plan2_id_foreign` (`type_plan2_id`),
  KEY `companies_type_plan3_id_foreign` (`type_plan3_id`),
  KEY `companies_type_plan4_id_foreign` (`type_plan4_id`),
  KEY `companies_sd_type_environment_id_foreign` (`eqdocs_type_environment_id`),
  KEY `companies_support_document_type_environment_id_foreign` (`support_document_type_environment_id`),
  KEY `companies_event_type_environment_id_foreign` (`event_type_environment_id`),
  CONSTRAINT `companies_country_id_foreign` FOREIGN KEY (`country_id`) REFERENCES `countries` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_event_type_environment_id_foreign` FOREIGN KEY (`event_type_environment_id`) REFERENCES `type_environments` (`id`),
  CONSTRAINT `companies_language_id_foreign` FOREIGN KEY (`language_id`) REFERENCES `languages` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_municipality_id_foreign` FOREIGN KEY (`municipality_id`) REFERENCES `municipalities` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_payroll_type_environment_id_foreign` FOREIGN KEY (`payroll_type_environment_id`) REFERENCES `type_environments` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_support_document_type_environment_id_foreign` FOREIGN KEY (`support_document_type_environment_id`) REFERENCES `type_environments` (`id`),
  CONSTRAINT `companies_tax_id_foreign` FOREIGN KEY (`tax_id`) REFERENCES `taxes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_currency_id_foreign` FOREIGN KEY (`type_currency_id`) REFERENCES `type_currencies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_document_identification_id_foreign` FOREIGN KEY (`type_document_identification_id`) REFERENCES `type_document_identifications` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_environment_id_foreign` FOREIGN KEY (`type_environment_id`) REFERENCES `type_environments` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_liability_id_foreign` FOREIGN KEY (`type_liability_id`) REFERENCES `type_liabilities` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_operation_id_foreign` FOREIGN KEY (`type_operation_id`) REFERENCES `type_operations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_organization_id_foreign` FOREIGN KEY (`type_organization_id`) REFERENCES `type_organizations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_plan2_id_foreign` FOREIGN KEY (`type_plan2_id`) REFERENCES `type_plans` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_plan3_id_foreign` FOREIGN KEY (`type_plan3_id`) REFERENCES `type_plans` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_plan4_id_foreign` FOREIGN KEY (`type_plan4_id`) REFERENCES `type_plans` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_plan_id_foreign` FOREIGN KEY (`type_plan_id`) REFERENCES `type_plans` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_type_regime_id_foreign` FOREIGN KEY (`type_regime_id`) REFERENCES `type_regimes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `companies_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `company_user` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint(20) unsigned NOT NULL,
  `user_id` bigint(20) unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `company_user_company_id_foreign` (`company_id`),
  KEY `company_user_user_id_foreign` (`user_id`),
  CONSTRAINT `company_user_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `company_user_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `countries` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `credit_note_discrepancy_responses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `credit_note_discrepancy_responses_sd` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `customers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `identification_number` varchar(15) NOT NULL,
  `dv` varchar(1) DEFAULT NULL,
  `name` varchar(500) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `address` varchar(120) DEFAULT NULL,
  `email` varchar(120) DEFAULT NULL,
  `password` varchar(191) DEFAULT NULL,
  `newpassword` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `companies_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `customers_identification_number_companies_id_unique` (`identification_number`,`companies_id`),
  KEY `customers_companies_id_foreign` (`companies_id`),
  CONSTRAINT `customers_companies_id_foreign` FOREIGN KEY (`companies_id`) REFERENCES `companies` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `debit_note_discrepancy_responses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `departments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `country_id` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `departments_country_id_foreign` (`country_id`),
  CONSTRAINT `departments_country_id_foreign` FOREIGN KEY (`country_id`) REFERENCES `countries` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `discounts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `documents` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `identification_number` varchar(25) DEFAULT NULL,
  `state_document_id` int(10) unsigned NOT NULL DEFAULT 1,
  `type_document_id` bigint(20) unsigned NOT NULL,
  `customer` varchar(15) NOT NULL,
  `prefix` char(191) DEFAULT NULL,
  `number` varchar(191) NOT NULL,
  `xml` varchar(191) DEFAULT NULL,
  `cufe` varchar(191) DEFAULT NULL,
  `type_invoice_id` int(10) unsigned DEFAULT NULL,
  `client_id` varchar(25) NOT NULL,
  `client` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`client`)),
  `currency_id` int(10) unsigned NOT NULL,
  `date_issue` datetime NOT NULL,
  `reference_id` int(10) unsigned DEFAULT NULL,
  `note_concept_id` int(10) unsigned DEFAULT NULL,
  `sale` double NOT NULL,
  `total_discount` double NOT NULL,
  `taxes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`taxes`)),
  `total_tax` double NOT NULL,
  `subtotal` double NOT NULL,
  `total` double NOT NULL,
  `version_ubl_id` int(10) unsigned NOT NULL,
  `ambient_id` int(10) unsigned NOT NULL,
  `request_api` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`request_api`)),
  `response_api` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`response_api`)),
  `response_dian` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`response_dian`)),
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `pdf` varchar(191) DEFAULT NULL,
  `aceptacion` tinyint(1) NOT NULL DEFAULT 0,
  `send_email_success` tinyint(1) NOT NULL DEFAULT 0,
  `send_email_date_time` datetime DEFAULT NULL,
  `cude_aceptacion` varchar(191) DEFAULT NULL,
  `payload_aceptacion` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload_aceptacion`)),
  PRIMARY KEY (`id`),
  KEY `documents_identification_number_index` (`identification_number`),
  KEY `documents_customer_index` (`customer`),
  KEY `documents_prefix_index` (`prefix`),
  KEY `documents_number_index` (`number`),
  KEY `documents_cufe_index` (`cufe`),
  KEY `documents_type_document_id_index` (`type_document_id`),
  KEY `documents_date_issue_index` (`date_issue`),
  KEY `documents_state_document_id_index` (`state_document_id`),
  CONSTRAINT `documents_type_document_id_foreign` FOREIGN KEY (`type_document_id`) REFERENCES `type_documents` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `events` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(5) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `health_type_document_identifications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `incoterms` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(500) DEFAULT NULL,
  `second_name` varchar(500) DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `item_type_id` char(2) NOT NULL,
  `internal_id` varchar(100) DEFAULT NULL,
  `date_of_due` date DEFAULT NULL,
  `sale_unit_price` decimal(16,6) NOT NULL,
  `purchase_unit_price` decimal(16,6) NOT NULL DEFAULT 0.000000,
  `commission_amount` decimal(8,2) DEFAULT NULL,
  `commission_type` varchar(255) DEFAULT NULL,
  `amount_plastic_bag_taxes` decimal(6,2) NOT NULL DEFAULT 0.10,
  `calculate_quantity` tinyint(1) NOT NULL DEFAULT 0,
  `sale_unit_price_set` decimal(16,6) DEFAULT NULL,
  `is_set` tinyint(1) NOT NULL DEFAULT 0,
  `model` varchar(255) DEFAULT NULL,
  `image` varchar(255) NOT NULL DEFAULT 'imagen-no-disponible.jpg',
  `image_medium` varchar(255) NOT NULL DEFAULT 'imagen-no-disponible.jpg',
  `image_small` varchar(255) NOT NULL DEFAULT 'imagen-no-disponible.jpg',
  `lot_code` varchar(255) DEFAULT NULL,
  `lots_enabled` tinyint(1) NOT NULL DEFAULT 0,
  `series_enabled` tinyint(1) NOT NULL DEFAULT 0,
  `percentage_of_profit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `has_perception` tinyint(1) NOT NULL DEFAULT 0,
  `percentage_perception` decimal(12,2) DEFAULT NULL,
  `attributes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`attributes`)),
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `status` tinyint(1) NOT NULL DEFAULT 1,
  `apply_store` tinyint(1) NOT NULL DEFAULT 0,
  `companies_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `items_name_unique` (`name`),
  UNIQUE KEY `items_internal_id_unique` (`internal_id`),
  KEY `items_companies_id_foreign` (`companies_id`),
  CONSTRAINT `items_companies_id_foreign` FOREIGN KEY (`companies_id`) REFERENCES `companies` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `languages` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `municipalities` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `department_id` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `codefacturador` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `municipalities_department_id_foreign` (`department_id`),
  CONSTRAINT `municipalities_department_id_foreign` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `payment_forms` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `payment_methods` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `prepaid_payment_types` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(5) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `received_documents` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `identification_number` bigint(20) NOT NULL,
  `dv` char(1) NOT NULL,
  `name_seller` varchar(255) NOT NULL,
  `state_document_id` int(10) unsigned NOT NULL DEFAULT 0,
  `type_document_id` bigint(20) unsigned NOT NULL,
  `customer` varchar(15) NOT NULL,
  `customer_name` varchar(255) DEFAULT NULL,
  `prefix` char(191) DEFAULT NULL,
  `number` varchar(191) NOT NULL,
  `xml` varchar(191) DEFAULT NULL,
  `cufe` varchar(191) DEFAULT NULL,
  `date_issue` datetime NOT NULL,
  `sale` double(10,2) NOT NULL,
  `subtotal` double(10,2) NOT NULL,
  `total` double(10,2) NOT NULL,
  `total_discount` double(10,2) NOT NULL,
  `total_tax` double(10,2) NOT NULL,
  `ambient_id` int(10) unsigned NOT NULL,
  `pdf` varchar(191) DEFAULT NULL,
  `acu_recibo` tinyint(1) NOT NULL DEFAULT 0,
  `rec_bienes` tinyint(1) NOT NULL DEFAULT 0,
  `aceptacion` tinyint(1) NOT NULL DEFAULT 0,
  `rechazo` tinyint(1) NOT NULL DEFAULT 0,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `cude_acu_recibo` varchar(191) DEFAULT NULL,
  `payload_acu_recibo` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload_acu_recibo`)),
  `cude_rec_bienes` varchar(191) DEFAULT NULL,
  `payload_rec_bienes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload_rec_bienes`)),
  `cude_aceptacion` varchar(191) DEFAULT NULL,
  `payload_aceptacion` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload_aceptacion`)),
  `cude_rechazo` varchar(191) DEFAULT NULL,
  `payload_rechazo` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload_rechazo`)),
  `request_api` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`request_api`)),
  PRIMARY KEY (`id`),
  KEY `received_documents_identification_number_index` (`identification_number`),
  KEY `received_documents_customer_index` (`customer`),
  KEY `received_documents_prefix_index` (`prefix`),
  KEY `received_documents_number_index` (`number`),
  KEY `received_documents_cufe_index` (`cufe`),
  KEY `received_documents_type_document_id_index` (`type_document_id`),
  KEY `received_documents_date_issue_index` (`date_issue`),
  CONSTRAINT `received_documents_type_document_id_foreign` FOREIGN KEY (`type_document_id`) REFERENCES `type_documents` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `reference_prices` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `resolutions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint(20) unsigned NOT NULL,
  `type_document_id` bigint(20) unsigned NOT NULL,
  `type_environment_id` bigint(20) unsigned DEFAULT NULL,
  `prefix` char(4) DEFAULT NULL,
  `resolution` varchar(191) DEFAULT NULL,
  `resolution_date` date DEFAULT NULL,
  `technical_key` varchar(191) DEFAULT NULL,
  `from` bigint(20) NOT NULL,
  `to` bigint(20) NOT NULL,
  `date_from` date DEFAULT NULL,
  `date_to` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resolutions_company_id_foreign` (`company_id`),
  KEY `resolutions_type_document_id_foreign` (`type_document_id`),
  KEY `resolutions_type_environment_id_foreign` (`type_environment_id`),
  CONSTRAINT `resolutions_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `resolutions_type_document_id_foreign` FOREIGN KEY (`type_document_id`) REFERENCES `type_documents` (`id`) ON DELETE CASCADE,
  CONSTRAINT `resolutions_type_environment_id_foreign` FOREIGN KEY (`type_environment_id`) REFERENCES `type_environments` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `sends` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint(20) unsigned NOT NULL,
  `type_document_id` bigint(20) unsigned NOT NULL,
  `year` year(4) NOT NULL,
  `next_consecutive` bigint(20) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sends_company_id_type_document_id_year_unique` (`company_id`,`type_document_id`,`year`),
  KEY `sends_type_document_id_foreign` (`type_document_id`),
  CONSTRAINT `sends_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `sends_type_document_id_foreign` FOREIGN KEY (`type_document_id`) REFERENCES `type_documents` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `software` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint(20) unsigned NOT NULL,
  `identifier` varchar(191) NOT NULL,
  `pin` varchar(191) NOT NULL,
  `identifier_payroll` varchar(191) NOT NULL,
  `pin_payroll` varchar(191) NOT NULL,
  `identifier_eqdocs` varchar(191) NOT NULL,
  `pin_eqdocs` varchar(191) NOT NULL,
  `url` varchar(191) NOT NULL,
  `url_payroll` varchar(191) NOT NULL,
  `url_eqdocs` varchar(191) NOT NULL,
  `url_support_document` varchar(191) DEFAULT 'https://vpfe-hab.dian.gov.co/WcfDianCustomerServices.svc',
  `identifier_support_document` varchar(191) DEFAULT NULL,
  `pin_support_document` varchar(191) DEFAULT NULL,
  `url_event` varchar(191) DEFAULT 'https://vpfe-hab.dian.gov.co/WcfDianCustomerServices.svc',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `software_company_id_foreign` (`company_id`),
  CONSTRAINT `software_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `taxes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `description` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_currencies` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_discounts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_document_identifications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `code_rips` varchar(2) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_documents` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) DEFAULT NULL,
  `cufe_algorithm` char(191) DEFAULT NULL,
  `prefix` char(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_environments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_generation_transmitions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(5) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_item_identifications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `code_agency` char(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_liabilities` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_operations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_organizations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_plans` (
  `id` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `qty_docs_invoice` bigint(20) unsigned NOT NULL DEFAULT 0,
  `qty_docs_payroll` bigint(20) unsigned NOT NULL DEFAULT 0,
  `qty_docs_radian` bigint(20) unsigned NOT NULL DEFAULT 0,
  `qty_docs_ds` bigint(20) unsigned NOT NULL DEFAULT 0,
  `period` bigint(20) unsigned NOT NULL DEFAULT 0,
  `state` tinyint(1) NOT NULL DEFAULT 1,
  `observations` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  UNIQUE KEY `type_plans_id_unique` (`id`),
  UNIQUE KEY `type_plans_name_unique` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_regimes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_rejections` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `type_spds` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `unit_measures` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `code` char(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `email` varchar(191) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(191) NOT NULL,
  `api_token` varchar(80) DEFAULT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `id_administrator` bigint(20) unsigned DEFAULT NULL,
  `mail_host` varchar(191) DEFAULT '',
  `mail_port` varchar(191) DEFAULT '',
  `mail_username` varchar(191) DEFAULT '',
  `mail_password` varchar(191) DEFAULT '',
  `mail_encryption` varchar(191) DEFAULT '',
  `status` tinyint(1) NOT NULL DEFAULT 0,
  `can_rips` tinyint(1) NOT NULL DEFAULT 0,
  `can_health` tinyint(1) NOT NULL DEFAULT 0,
  `code_service_provider` varchar(191) DEFAULT NULL,
  `document_number` varchar(191) DEFAULT NULL,
  `document_type_id` bigint(20) unsigned DEFAULT NULL,
  `url_fevrips` varchar(191) DEFAULT NULL,
  `mail_from_address` varchar(191) DEFAULT '',
  `mail_from_name` varchar(191) DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  UNIQUE KEY `users_api_token_unique` (`api_token`),
  KEY `users_id_administrator_foreign` (`id_administrator`),
  KEY `users_document_type_id_foreign` (`document_type_id`),
  CONSTRAINT `users_document_type_id_foreign` FOREIGN KEY (`document_type_id`) REFERENCES `health_type_document_identifications` (`id`),
  CONSTRAINT `users_id_administrator_foreign` FOREIGN KEY (`id_administrator`) REFERENCES `administrators` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `whatsapp_configs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `url_whatsapp` varchar(191) DEFAULT NULL,
  `token_whatsapp` varchar(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `whatsapp_configs_user_id_foreign` (`user_id`),
  CONSTRAINT `whatsapp_configs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `type_plans` (`id`, `name`, `qty_docs_invoice`, `qty_docs_payroll`, `qty_docs_radian`, `qty_docs_ds`, `period`, `state`, `observations`, `created_at`, `updated_at`) VALUES (0, 'Default - No Plan - Unlimited', 0, 0, 0, 0, 0, 1, 'Default - No Plan - Unlimited', NOW(), NOW());

INSERT IGNORE INTO `administrators` (`id`, `identification_number`, `dv`, `name`, `address`, `phone`, `email`, `contact_name`, `password`, `plan`, `state`, `created_at`, `updated_at`) VALUES (1, '9999999999', '9', 'DEFAULT ADMINISTRATOR', 'ZZZZZZZZZZZZZZZZZZZZZZZZ', '9999999', 'default@default.com', 'ZZZZZZZZZZZZZZZZZZZZZZZZ', '', '', 1, NOW(), NOW());

SET FOREIGN_KEY_CHECKS = 1;
