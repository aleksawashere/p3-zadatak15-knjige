CREATE TABLE "books" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"title" varchar(200) NOT NULL,
	"author" varchar(100) NOT NULL,
	"year" integer NOT NULL,
	"created_at" timestamp DEFAULT now()
);
