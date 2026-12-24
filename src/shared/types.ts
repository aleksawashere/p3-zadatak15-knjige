// oblik podataka koji vraća GET /api/books
export type BookDto = {
    id: string;
    title: string;
    author: string;
    year: number;
};
