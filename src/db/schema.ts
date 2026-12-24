import { integer, pgTable, timestamp, uuid, varchar } from "drizzle-orm/pg-core";

export const books = pgTable("books", {
    id: uuid().primaryKey().defaultRandom(),
    title: varchar({ length: 200 }).notNull(),
    author: varchar({ length: 100 }).notNull(),
    year: integer().notNull(),
    createdAt: timestamp("created_at").defaultNow(),
});
