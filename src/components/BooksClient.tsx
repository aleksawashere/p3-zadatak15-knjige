"use client";

import BookCard from "@/components/BookCard";
import { BookDto } from "@/shared/types";
import { useEffect, useState } from "react";

export default function BooksClient() {
    const [error, setError] = useState("");
    // ZAHTEV 5: stanje books

    const handleLoad = async () => {
        // ZAHTEV 6: učitati knjige sa GET /api/books

    };

    const handleDelete = async (id: string) => {
        // ZAHTEV 7: obrisati knjigu preko DELETE /api/books/[id]

    };

    useEffect(() => {
        // ZAHTEV 5: pozvati handleLoad

    }, []);

    return (
        <>
            {error && <p className="mb-4 text-red-600">{error}</p>}
            <div className="grid gap-4 sm:grid-cols-2">
                {/* ZAHTEV 8: prikazati svaku knjigu komponentom BookCard */}
            </div>
        </>
    );
}
