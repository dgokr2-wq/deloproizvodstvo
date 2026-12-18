BEGIN;
CREATE TABLE correspondent (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 name text NOT NULL CHECK (btrim(name) <> '')
);
CREATE TABLE employee (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 login text NOT NULL UNIQUE,
 name text NOT NULL,
 role text NOT NULL CHECK(role IN ('clerk','manager','worker','admin')),
 active boolean NOT NULL DEFAULT true
);
CREATE TABLE file_case (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 code text NOT NULL UNIQUE,
 title text NOT NULL,
 is_open boolean NOT NULL DEFAULT true
);
CREATE TABLE document (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 sender_id bigint NOT NULL REFERENCES correspondent,
 case_id bigint REFERENCES file_case,
 reg_no text NOT NULL UNIQUE CHECK (btrim(reg_no)<>''),
 request_id uuid NOT NULL UNIQUE,
 received_at timestamptz NOT NULL,
 registered_at timestamptz NOT NULL DEFAULT current_timestamp,
 subject text NOT NULL CHECK (btrim(subject)<>''),
 state text NOT NULL DEFAULT 'registered' CHECK (state IN ('registered','assigned','review','accepted','filed')),
 revision integer NOT NULL DEFAULT 1 CHECK (revision>0),
 CHECK (received_at<=registered_at),
 CHECK ((state='filed')=(case_id IS NOT NULL))
);
CREATE TABLE task (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 document_id bigint UNIQUE NOT NULL REFERENCES document,
 employee_id bigint NOT NULL REFERENCES employee,
 instruction text NOT NULL CHECK (btrim(instruction)<>''),
 assigned_at timestamptz NOT NULL DEFAULT current_timestamp,
 due_at timestamptz NOT NULL CHECK (due_at>assigned_at),
 accepted_at timestamptz,
 result text,
 CHECK (accepted_at IS NULL OR (accepted_at>=assigned_at AND NULLIF(btrim(result),'') IS NOT NULL))
);
CREATE TABLE attachment (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 document_id bigint NOT NULL REFERENCES document,
 storage_key text NOT NULL UNIQUE,
 sha256 char(64) NOT NULL
);
CREATE TABLE document_event (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 document_id bigint NOT NULL REFERENCES document,
 actor_id bigint NOT NULL REFERENCES employee,
 happened_at timestamptz NOT NULL DEFAULT current_timestamp,
 revision integer NOT NULL CHECK (revision>0),
 action text NOT NULL,
 detail text,
 UNIQUE(document_id,revision),
 CHECK (action<>'return' OR NULLIF(btrim(detail),'') IS NOT NULL)
);
CREATE TABLE outbox (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 event_id bigint NOT NULL UNIQUE REFERENCES document_event,
 recipient text NOT NULL,
 attempts integer NOT NULL DEFAULT 0 CHECK(attempts>=0),
 next_try timestamptz NOT NULL DEFAULT current_timestamp,
 sent_at timestamptz
);
CREATE INDEX assigned_due ON task (employee_id,due_at) WHERE accepted_at IS NULL;
CREATE INDEX document_register ON document(registered_at DESC);
CREATE INDEX pending_mail ON outbox(next_try) WHERE sent_at IS NULL;
COMMIT;
