import { db } from "@/db";
import { books } from "@/db/schema";
import { eq } from "drizzle-orm";
import { NextResponse } from "next/server";

type Params = { params: Promise<{ id: string }> };

// DELETE /api/books/[id]
export async function DELETE(_req: Request, { params }: Params) {
    const { id } = await params;

    // ZAHTEV 4: obrisati knjigu (200), knjiga ne postoji (404), greška (500)
    try {
        const [book] = await db
            .delete(books)
            .where(eq(books.id, id))
            .returning();

        if (!book) {
            return NextResponse.json({ error: "Knjiga ne postoji" }, { status: 404 });
        }
        return NextResponse.json({ message: "Knjiga je obrisana" });
    } catch {
        return NextResponse.json({ error: "Greška pri brisanju knjige" }, { status: 500 });
    }
}
