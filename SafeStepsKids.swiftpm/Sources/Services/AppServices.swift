import Foundation

final class AppServices {
    static let shared = AppServices()

    let scenarioRepository: ScenarioRepository
    let progressStore: ProgressStore
    let parentSettingsStore: ParentSettingsStore
    let pdfCardBuilder: PDFCardBuilder
    let audioCueService: AudioCueService

    private init() {
        scenarioRepository = ScenarioRepository()
        progressStore = ProgressStore()
        parentSettingsStore = ParentSettingsStore()
        pdfCardBuilder = PDFCardBuilder()
        audioCueService = AudioCueService()
    }
}
