import UIKit

final class SolarSystemViewController: UIViewController {

    private enum Segue {
        static let showPlanet = "showPlanet"
    }

    // MARK: - Outlets

    @IBOutlet private weak var solarSystemView: SolarSystemView!
    @IBOutlet private weak var dateLabel: UILabel!
    @IBOutlet private weak var dateSlider: UISlider!

    // MARK: - Properties

    private let planets = SolarSystemCatalog.loadPlanets()
    private var selectedPlanet: Planet?

    /// The slider value is a number of days away from today (−10 years ... +10 years).
    private var selectedDate: Date {
        let days = Int(dateSlider.value.rounded())
        return Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        solarSystemView.planets = planets
        solarSystemView.onPlanetTap = { [weak self] planet in
            self?.selectedPlanet = planet
            self?.performSegue(withIdentifier: Segue.showPlanet, sender: nil)
        }
        updateDate()
    }

    // MARK: - Actions

    @IBAction private func sliderChanged(_ sender: UISlider) {
        updateDate()
    }

    @IBAction private func todayTapped(_ sender: UIButton) {
        dateSlider.setValue(0, animated: true)
        updateDate()
    }

    private func updateDate() {
        let date = selectedDate
        solarSystemView.date = date
        dateLabel.text = Formatters.displayDate.string(from: date)
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == Segue.showPlanet,
              let detail = segue.destination as? PlanetDetailViewController else { return }
        detail.planet = selectedPlanet
    }
}
