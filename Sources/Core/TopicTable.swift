import Foundation

/// Topics from a table made elsewhere: Markdown, or cells copied from Numbers or Excel.
///
/// Columns are found by the block titles in the header. Rows are found by a date like `02.03`
/// or `2026-03-02`; without dates the first row is the first day of the plan.
struct TopicTable: Equatable, Sendable {
    private struct Row: Equatable {
        var month: Int?
        var day: Int?
        var topics: [String: String]
    }

    private var rows: [Row] = []

    /// nil if no header has a title from `columns`.
    init?(_ text: String, columns: [TopicColumn]) {
        var header: [Int: [String]]?
        for line in text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
            let cells = Self.cells(of: String(line))
            guard let columnIDs = header else {
                header = Self.header(cells, columns: columns)
                continue
            }
            // A line without topic cells ends the table. There can be other tables below.
            if cells.count <= columnIDs.keys.min() ?? 0 { break }
            if cells.allSatisfy(Self.isSeparator) { continue }
            rows.append(Self.row(cells, columnIDs: columnIDs))
        }
        if header == nil { return nil }
    }

    func topics(number: Int, day: CalendarDay) -> [String: String] {
        if rows.contains(where: { $0.month != nil }) {
            return rows.first { $0.month == day.month && $0.day == day.day }?.topics ?? [:]
        }
        return rows.indices.contains(number - 1) ? rows[number - 1].topics : [:]
    }

    private static func cells(of line: String) -> [String] {
        let isMarkdown = line.hasPrefix("|")
        var cells = line.split(separator: isMarkdown ? "|" : "\t", omittingEmptySubsequences: false)
        if isMarkdown {
            cells.removeFirst()
            if cells.last?.allSatisfy(\.isWhitespace) == true { cells.removeLast() }
        }
        return cells.map { $0.trimmingCharacters(in: .whitespaces) }
    }

    /// Cell index -> block ids. Blocks with the same title share one column.
    private static func header(_ cells: [String], columns: [TopicColumn]) -> [Int: [String]]? {
        var result: [Int: [String]] = [:]
        for (index, cell) in cells.enumerated() {
            let ids = columns.filter { $0.title.lowercased() == cell.lowercased() }.map(\.id)
            if !ids.isEmpty { result[index] = ids }
        }
        return result.isEmpty ? nil : result
    }

    private static func isSeparator(_ cell: String) -> Bool {
        cell.contains("-") && cell.allSatisfy { "-: ".contains($0) } && cell.count > 1
    }

    private static func row(_ cells: [String], columnIDs: [Int: [String]]) -> Row {
        var row = Row(topics: [:])
        for (index, cell) in cells.enumerated() {
            if let ids = columnIDs[index] {
                // A dash is an empty cell in many tables.
                if cell.isEmpty || cell == "-" { continue }
                for id in ids { row.topics[id] = cell }
            } else if row.month == nil, let (month, day) = monthAndDay(cell) {
                row.month = month
                row.day = day
            }
        }
        return row
    }

    private static func monthAndDay(_ cell: String) -> (month: Int, day: Int)? {
        if let day = CalendarDay(String(cell.prefix(10))) { return (day.month, day.day) }
        guard let match = cell.prefixMatch(of: /(\d{1,2})\.(\d{1,2})(?!\d)/),
            let day = Int(match.1), let month = Int(match.2),
            (1...12).contains(month), (1...31).contains(day)
        else { return nil }
        return (month, day)
    }
}
