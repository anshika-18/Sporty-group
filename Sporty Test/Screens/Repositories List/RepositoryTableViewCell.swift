import UIKit

/// A cell displaying the basic information of a GitHub repository.
final class RepositoryTableViewCell: UITableViewCell {
    /// The name of the repository.
    var name: String? {
        get {
            nameLabel.text
        }
        set {
            nameLabel.text = newValue
        }
    }

    /// The description of the repository.
    var descriptionText: String? {
        get {
            descriptionLabel.text
        }
        set {
            descriptionLabel.text = newValue
        }
    }

    /// The star count of the repository. This text should be pre-formatted.
    var starCountText: String? {
        get {
            starCountLabel.text
        }
        set {
            starCountLabel.text = newValue
        }
    }

    private let nameLabel: UILabel = {
        let label = UILabel()
        let baseFont = UIFont.preferredFont(forTextStyle: .body)
        let boldDescriptor = baseFont.fontDescriptor.withSymbolicTraits(.traitBold)
        label.font = boldDescriptor.flatMap { UIFont(descriptor: $0, size: 0) } ?? baseFont
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0 // Allow title to wrap if needed
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let starImageView: UIImageView = {
        let imageView = UIImageView()
        let configuration = UIImage.SymbolConfiguration(font: .preferredFont(forTextStyle: .caption1))
        imageView.image = UIImage(systemName: "star.fill", withConfiguration: configuration)
        imageView.tintColor = .systemYellow
        return imageView
    }()

    private let starCountLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedSystemFont(ofSize: UIFont.preferredFont(forTextStyle: .caption1).pointSize, weight: .regular)
        label.textColor = .secondaryLabel
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupLayout()
    }

    private func setupLayout() {
        // Horizontal stack for [Star Image + Count]
        // This ensures the star icon stays glued to the number
        let starStack = UIStackView(arrangedSubviews: [starImageView, starCountLabel])
        starStack.axis = .horizontal
        starStack.spacing = 4
        starStack.alignment = .center

        // Main Header Stack [Title + Star Stack]
        // We use a horizontal stack that can wrap or a vertical stack if preferred.
        // To precisely match "modify layout when they don't fit", we use a vertical master stack.
        let headerStack = UIStackView(arrangedSubviews: [nameLabel, starStack])
        headerStack.axis = .horizontal
        headerStack.distribution = .fill
        headerStack.alignment = .firstBaseline
        headerStack.spacing = 8
        
        // Key Trick: Lower the hugging priority of the name so it takes up space,
        // but set the starStack to never compress.
        starStack.setContentCompressionResistancePriority(.required, for: .horizontal)

        // Root vertical stack
        let rootStack = UIStackView(arrangedSubviews: [headerStack, descriptionLabel])
        rootStack.axis = .vertical
        rootStack.spacing = 4
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(rootStack)

        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: contentView.layoutMarginsGuide.topAnchor),
            rootStack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            rootStack.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
