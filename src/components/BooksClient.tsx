"use client";

import BookCard from "@/components/BookCard";
import { BookDto } from "@/shared/types";
import { useEffect, useState } from "react";

export default function BooksClient() {
    const [error, setError] = useState("");
    // ZAHTEV 5: stanje books
    const [books, setBooks] = useState<BookDto[]>([]);

    const handleLoad = async () => {
        // ZAHTEV 6: učitati knjige sa GET /api/books
        const res = await fetch("/api/books");
        const data = await res.json();

        if (!res.ok) {
            setError(data.error);
            return;
        }
        setBooks(data);
    };

    const handleDelete = async (id: string) => {
        // ZAHTEV 7: obrisati knjigu preko DELETE /api/books/[id]
        const res = await fetch(`/api/books/${id}`, { method: "DELETE" });
        const data = await res.json();

        if (!res.ok) {
            setError(data.error);
            return;
        }
        setError("");
        setBooks((prev) => prev.filter((book) => book.id !== id));
    };

    useEffect(() => {
        // ZAHTEV 5: pozvati handleLoad
        handleLoad();
    }, []);

    return (
        <>
            {error && <p className="mb-4 text-red-600">{error}</p>}
            <div className="grid gap-4 sm:grid-cols-2">
                {/* ZAHTEV 8: prikazati svaku knjigu komponentom BookCard */}
                {books.map((book) => (
                    <BookCard
                        key={book.id}
                        title={book.title}
                        author={book.author}
                        year={book.year}
                        onDelete={() => handleDelete(book.id)}
                    />
                ))}
            </div>
        </>
    );
}
