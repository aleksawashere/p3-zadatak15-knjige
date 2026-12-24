import { db } from "@/db";
import { books } from "@/db/schema";
import { NextResponse } from "next/server";

// GET /api/books
export async function GET() {
    // ZAHTEV 3: vratiti sve knjige sortirane po naslovu (200) ili grešku (500)
    try {
        const data = await db
            .select({ id: books.id, title: books.title, author: books.author, year: books.year })
            .from(books)
            .orderBy(books.title);

        return NextResponse.json(data);
    } catch {
        return NextResponse.json({ error: "Greška pri učitavanju knjiga" }, { status: 500 });
    }
}
