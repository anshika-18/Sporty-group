//
//  RepositoriesViewModel.swift
//  Sporty Test
//
//  Created by Anshika Jain on 19/03/26.
//

import Foundation
import GitHubAPI
import Combine
import MockLiveServer

@MainActor
final class RepositoriesViewModel {
    // MARK: - Properties
    let gitHubAPI: GitHubAPI
    private let mockLiveServer: MockLiveServer
    private let organizationName = "swiftlang"
    private var liveSubscriptions: [Int: AnyCancellable] = [:]
    
    // State for the View to observe
    @Published private(set) var repositories: [GitHubMinimalRepository] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    // MARK: - Initializer
    init(gitHubAPI: GitHubAPI, mockLiveServer: MockLiveServer) {
        self.gitHubAPI = gitHubAPI
        self.mockLiveServer = mockLiveServer
    }

    // MARK: - API Call to get Data
    func loadRepositories() async {
        isLoading = true
        do {
            let fetchedRepos = try await gitHubAPI.repositoriesForOrganisation(organizationName)
            self.repositories = fetchedRepos
            
            // CRITICAL: Call the live updates here!
            await startLiveUpdates(for: fetchedRepos)
            
        } catch {
            print("Error: \(error)")
        }
        isLoading = false
    }
    
    func refresh() async {
        await loadRepositories()
    }
    
    private func startLiveUpdates(for repos: [GitHubMinimalRepository]) async {
        // Clear old subscriptions first
        liveSubscriptions.removeAll()

        for repo in repos {
            do {
                // Subscribe to the actor
                let cancellable = try await mockLiveServer.subscribeToRepo(
                    repoId: repo.id,
                    currentStars: repo.stargazersCount
                ) { [weak self] newStars in
                    // This closure is @Sendable and runs on the Actor's thread
                    Task { @MainActor in
                        self?.updateStarCount(repoId: repo.id, count: newStars)
                    }
                }
                
                // Keep the subscription alive
                liveSubscriptions[repo.id] = cancellable
            } catch {
                print("Failed to subscribe to repo \(repo.id)")
            }
        }
    }
    
    private func updateStarCount(repoId: Int, count: Int) {
        if let index = repositories.firstIndex(where: { $0.id == repoId }) {
            // Update the element in our @Published array
            repositories[index].stargazersCount = count
            // Note: In UIKit, this triggers the Combine sink in your VC to call reloadData()
        }
    }
    
    func repository(at index: Int) -> GitHubMinimalRepository {
        repositories[index]
    }
    
    var numberOfRepositories: Int {
        repositories.count
    }
}
