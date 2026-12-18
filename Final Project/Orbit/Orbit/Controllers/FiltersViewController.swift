import UIKit

/// Custom delegate protocol: how the filters screen sends its result back to the list.
/// `AnyObject` lets us keep the delegate `weak` and avoid a retain cycle.
protocol FiltersViewControllerDelegate: AnyObject {
    func filtersViewController(_ controller: FiltersViewController, didApply filter: NewsFilter)
}

final class FiltersViewController: UIViewController {

    weak var delegate: FiltersViewControllerDelegate?

    /// The filter currently used by the list, so the form opens with the same values.
    var initialFilter = NewsFilter()

    // MARK: - Outlets

    @IBOutlet private weak var searchTextField: UITextField!
    @IBOutlet private weak var sortSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var imagesOnlySwitch: UISwitch!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        searchTextField.delegate = self
        searchTextField.text = initialFilter.searchText
        sortSegmentedControl.selectedSegmentIndex = initialFilter.sortOrder.rawValue
        imagesOnlySwitch.isOn = initialFilter.onlyWithImages
    }

    // MARK: - Actions

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func applyTapped(_ sender: UIBarButtonItem) {
        let filter = NewsFilter(
            searchText: searchTextField.text?.trimmingCharacters(in: .whitespaces) ?? "",
            sortOrder: SortOrder(rawValue: sortSegmentedControl.selectedSegmentIndex) ?? .newestFirst,
            onlyWithImages: imagesOnlySwitch.isOn
        )
        delegate?.filtersViewController(self, didApply: filter)
        dismiss(animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension FiltersViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
