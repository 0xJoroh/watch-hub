import Foundation

@MainActor
final class DetailViewModel: ObservableObject {
    @Published var detail: MediaDetail?
    @Published var isLoading = false
    @Published var error: String?

    private let service = TMDBService.shared

    func load(item: MediaItem) async {
        guard detail == nil else { return }
        isLoading = true
        error = nil
        do {
            detail = try await service.fetchDetail(for: item)
        } catch {
            self.error = "Couldn't load details. Please try again."
        }
        isLoading = false
    }

    func reload(item: MediaItem) async {
        detail = nil
        await load(item: item)
    }
}
