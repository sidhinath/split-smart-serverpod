BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "expense" (
    "id" bigserial PRIMARY KEY,
    "groupName" text NOT NULL,
    "title" text NOT NULL,
    "amount" double precision NOT NULL,
    "paidBy" text NOT NULL,
    "splitAmong" json NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);


--
-- MIGRATION VERSION FOR split_smart
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('split_smart', '20261216060758660', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261216060758660', "timestamp" = now();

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
