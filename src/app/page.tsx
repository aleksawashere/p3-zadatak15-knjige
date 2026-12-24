import BooksClient from "@/components/BooksClient";

export default function Home() {
    return (
        <main className="mx-auto max-w-3xl p-6">
            <h1 className="mb-4 text-2xl font-bold">Knjige</h1>
            <BooksClient />
        </main>
    );
}
