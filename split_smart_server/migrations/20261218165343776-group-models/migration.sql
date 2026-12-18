BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "group" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "code" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "group__code__unique_idx" ON "group" USING btree ("code");

--
-- Existing expenses need a group. Seed a fallback group and backfill them
-- instead of dropping and recreating the expense table (which would lose data).
--
INSERT INTO "group" ("name", "code", "createdAt")
    VALUES ('Default group', '000000', now());

ALTER TABLE "expense"
    ADD COLUMN "groupId" bigint NOT NULL DEFAULT 1;
ALTER TABLE "expense"
    ALTER COLUMN "groupId" DROP DEFAULT;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "member_profile" (
    "id" bigserial PRIMARY KEY,
    "groupId" bigint NOT NULL,
    "upiId" text
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "settlement" (
    "id" bigserial PRIMARY KEY,
    "groupId" bigint NOT NULL,
    "fromMember" text NOT NULL,
    "toMember" text NOT NULL,
    "amount" double precision NOT NULL,
    "status" text NOT NULL DEFAULT 'pending'::text,
    "utrNote" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "expense"
    ADD CONSTRAINT "expense_fk_0"
    FOREIGN KEY("groupId")
    REFERENCES "group"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "member_profile"
    ADD CONSTRAINT "member_profile_fk_0"
    FOREIGN KEY("groupId")
    REFERENCES "group"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "settlement"
    ADD CONSTRAINT "settlement_fk_0"
    FOREIGN KEY("groupId")
    REFERENCES "group"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR split_smart
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('split_smart', '20261218165343776-group-models', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218165343776-group-models', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
