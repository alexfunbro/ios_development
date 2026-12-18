import UIKit

final class PlanetDetailViewController: CelestialBodyDetailViewController {

    private enum Segue {
        static let showMoon = "showMoon"
    }

    private let moonCellIdentifier = "MoonCell"

    /// Set by the Solar System screen before this screen appears.
    var planet: Planet?

    // MARK: - Outlets

    @IBOutlet private weak var moonsHeaderLabel: UILabel!
    @IBOutlet private weak var moonsTableView: UITableView!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let planet else { return }
        showHeader(for: planet)
        moonsHeaderLabel.text = planet.moons.isEmpty ? "NO MOONS" : "MOONS"
        moonsTableView.dataSource = self
        moonsTableView.delegate = self
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == Segue.showMoon,
              let detail = segue.destination as? MoonDetailViewController,
              let cell = sender as? UITableViewCell,
              let indexPath = moonsTableView.indexPath(for: cell) else { return }
        detail.moon = planet?.moons[indexPath.row]
    }
}

// MARK: - UITableViewDataSource

extension PlanetDetailViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        planet?.moons.count ?? 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: moonCellIdentifier, for: indexPath)
        guard let moon = planet?.moons[indexPath.row] else { return cell }

        var content = cell.defaultContentConfiguration()
        content.text = moon.name
        content.secondaryText = moon.shortFacts
        content.secondaryTextProperties.color = .secondaryLabel
        content.image = UIImage(systemName: "moon.fill")
        content.imageProperties.tintColor = moon.color
        cell.contentConfiguration = content
        return cell
    }
}

// MARK: - UITableViewDelegate

extension PlanetDetailViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
