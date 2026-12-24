import { db } from "./index";
import { books } from "./schema";

await db.insert(books).values([
    { id: "00000000-0000-0000-0000-000000000b01", title: "Na Drini ćuprija", author: "Ivo Andrić", year: 1945 },
    { id: "00000000-0000-0000-0000-000000000b02", title: "Seobe", author: "Miloš Crnjanski", year: 1929 },
    { id: "00000000-0000-0000-0000-000000000b03", title: "Derviš i smrt", author: "Meša Selimović", year: 1966 },
    { id: "00000000-0000-0000-0000-000000000b04", title: "Koreni", author: "Dobrica Ćosić", year: 1954 },
]).onConflictDoNothing();

process.exit(0);
