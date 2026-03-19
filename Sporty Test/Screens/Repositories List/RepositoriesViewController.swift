import UIKit
import Combine
import MockLiveServer

final class RepositoriesViewController: UITableViewController {
    private let viewModel: RepositoriesViewModel
    private var cancellables = Set<AnyCancellable>()

    init(viewModel: RepositoriesViewModel) {
        self.viewModel = viewModel
        super.init(style: .insetGrouped)
        title = "swiftlang"
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupRefreshControl()
        setupBindings()
        Task {
            await viewModel.loadRepositories()
        }
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
                image: UIImage(systemName: "key.fill"),
                style: .plain,
                target: self,
                action: #selector(presentTokenAlert)
            )
    }
    
    private func setupRefreshControl() {
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        refreshControl.tintColor = .systemBlue
        refreshControl.attributedTitle = NSAttributedString(string: "Updating Repositories...")
        self.refreshControl = refreshControl
    }
    
    @objc private func handleRefresh() {
        Task {
            await viewModel.refresh()
        }
    }

    private func setupTableView() {
        tableView.register(RepositoryTableViewCell.self, forCellReuseIdentifier: "RepositoryCell")
    }

    private func setupBindings() {
        viewModel.$isLoading
            .receive(on: RunLoop.main)
            .sink { [weak self] isLoading in
                if !isLoading {
                    self?.refreshControl?.endRefreshing()
                }
            }
            .store(in: &cancellables)
        
        // Observe repositories changes to reload data
        viewModel.$repositories
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                UIView.performWithoutAnimation {
                    self?.tableView.reloadData()
                }
            }
            .store(in: &cancellables)
    }
    
    @objc private func presentTokenAlert() {
        let alert = UIAlertController(
            title: "GitHub Token",
            message: "Enter your Personal Access Token for higher rate limits.",
            preferredStyle: .alert
        )

        alert.addTextField { textField in
            textField.placeholder = "ghp_xxxxxxxxxxxx"
            textField.isSecureTextEntry = true // Hide the token as you type
            textField.text = KeychainHelper.read(service: "github-api") // Pre-fill
        }

        let saveAction = UIAlertAction(title: "Save", style: .default) { _ in
            if let token = alert.textFields?.first?.text {
                KeychainHelper.save(token, service: "github-api")
                print("Token saved successfully.")
            }
        }

        alert.addAction(saveAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        present(alert, animated: true)
    }
}

extension RepositoriesViewController {
    // MARK: - UITableViewDataSource
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfRepositories
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let repo = viewModel.repository(at: indexPath.row)
        let cell = tableView.dequeueReusableCell(withIdentifier: "RepositoryCell", for: indexPath) as! RepositoryTableViewCell
        
        cell.name = repo.name
        cell.descriptionText = repo.description
        cell.starCountText = repo.stargazersCount.formatted()
        
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let repo = viewModel.repository(at: indexPath.row)
        let viewController = RepositoryViewController(
            minimalRepository: repo,
            gitHubAPI: viewModel.gitHubAPI
        )
        show(viewController, sender: self)
    }
}
