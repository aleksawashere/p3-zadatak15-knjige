type Props = {
    title: string;
    author: string;
    year: number;
    // ZAHTEV 8: prop onDelete
    onDelete: () => void;
};

export default function BookCard(props: Props) {
    return (
        <div className="rounded-lg border p-4 shadow-sm">
            <h2 className="text-lg font-semibold">{props.title}</h2>
            <p className="text-sm text-gray-500">{`${props.author}, ${props.year}`}</p>
            {/* ZAHTEV 8: dugme Obriši */}
            <button onClick={props.onDelete} className="mt-3 rounded border border-red-300 px-2 py-1 text-sm text-red-700">
                Obriši
            </button>
        </div>
    );
}
