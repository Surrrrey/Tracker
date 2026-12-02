import UIKit

final class CategoryCell: UITableViewCell {
    
    //MARK: - Layout
    
    private let background = UIColor(resource: .backgroundDay)
    
    private let titleLabel = UILabel()
    private let titleFont = UIFont.systemFont(ofSize: 17, weight: .regular)
    private let textColor = UIColor(resource: .blackDay)
    
    private let pickedMarkView = UIImageView()
    private let pickedMark = UIImage(systemName: "checkmark")
    private let pickedMarkTintColor = UIColor(resource: .ypBlue)
    private let pickedMarkViewWidthAndHeight = 24.0
    
    private let separatorView = UIView()
    private let separatorHeight = 0.5
    private let separatorColor = UIColor(resource: .ypGray)
    
    //MARK: - Properties
    
    static let reuseIdentifier = "CategoryCell"
        
    //MARK: - Init
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        configCell()
    }
    
    required init?(coder: NSCoder) {
        nil
    }
    
    func configure(with model: CategoryCellViewModel) {
        titleLabel.text = model.title
        pickedMarkView.isHidden = !model.isSelected
        separatorView.isHidden = model.isLast
    }
    
    private func configCell() {
        backgroundColor = background
        
        configPickedMark()
        configTitleLabel()
        configSeparator()
    }
    
    private func configTitleLabel() {
        titleLabel.font = titleFont
        titleLabel.textColor = textColor
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: pickedMarkView.leadingAnchor)
        ])
    }
    
    private func configPickedMark() {
        pickedMarkView.image = pickedMark
        pickedMarkView.tintColor = pickedMarkTintColor
        pickedMarkView.isHidden = true
        
        pickedMarkView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(pickedMarkView)
        
        NSLayoutConstraint.activate([
            pickedMarkView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            pickedMarkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            pickedMarkView.widthAnchor.constraint(equalToConstant: pickedMarkViewWidthAndHeight),
            pickedMarkView.heightAnchor.constraint(equalToConstant: pickedMarkViewWidthAndHeight)
        ])
    }
    
    private func configSeparator() {
        separatorView.backgroundColor = separatorColor
        separatorView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(separatorView)

        NSLayoutConstraint.activate([
            separatorView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            separatorView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            separatorView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: separatorHeight)
        ])
    }
}
