BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "expense" (
    "id" bigserial PRIMARY KEY,
    "groupId" bigint NOT NULL,
    "title" text NOT NULL,
    "amountPaise" bigint NOT NULL,
    "paidBy" text NOT NULL,
    "splitBetween" json NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "expense_group" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "members" json NOT NULL
);


--
-- MIGRATION VERSION FOR expense_splitter
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('expense_splitter', '20261216070349316', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261216070349316', "timestamp" = now();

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
