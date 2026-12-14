import UIKit

final class StatisticCardView: UIView {

    //MARK: - Layout Properties

    private let gradientLayer = CAGradientLayer()
    private let borderMask = CAShapeLayer()

    private let valueLabel = UILabel()
    private let valueFont = UIFont.systemFont(ofSize: 34, weight: .bold)
    private let valueTextColor = UIColor(resource: .blackDay)

    private let titleLabel = UILabel()
    private let titleFont = UIFont.systemFont(ofSize: 12, weight: .medium)
    private let titleTextColor = UIColor(resource: .blackDay)

    private let borderWidth = 1.0

    //MARK: - Properties

    var value: String = "" {
        didSet { valueLabel.text = value }
    }

    var title: String = "" {
        didSet { titleLabel.text = title }
    }

    //MARK: - Lifecycle

    override init(frame: CGRect) {
        super.init(frame: frame)

        layer.cornerRadius = 16
        backgroundColor = .clear

        configGradientBorder()
        configValueLabel()
        configTitleLabel()
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        gradientLayer.frame = bounds
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)

        borderMask.frame = bounds
        borderMask.path = UIBezierPath(
            roundedRect: bounds.insetBy(dx: borderWidth / 2, dy: borderWidth / 2),
            cornerRadius: layer.cornerRadius
        ).cgPath
    }

    //MARK: - Private Methods

    private func configGradientBorder() {
        gradientLayer.colors = [
            UIColor(resource: .gradientFirst).cgColor,
            UIColor(resource: .gradientSecond).cgColor,
            UIColor(resource: .gradientThird).cgColor
        ]

        borderMask.fillColor = UIColor.clear.cgColor
        borderMask.strokeColor = UIColor.black.cgColor
        borderMask.lineWidth = borderWidth

        gradientLayer.mask = borderMask
        layer.addSublayer(gradientLayer)
    }

    private func configValueLabel() {
        valueLabel.font = valueFont
        valueLabel.textColor = valueTextColor
        valueLabel.textAlignment = .left
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        addSubview(valueLabel)
        
        NSLayoutConstraint.activate([
            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            valueLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12)
        ])
    }

    private func configTitleLabel() {
        titleLabel.font = titleFont
        titleLabel.textColor = titleTextColor
        titleLabel.textAlignment = .left
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 7),
            titleLabel.leadingAnchor.constraint(equalTo: valueLabel.leadingAnchor)
        ])
    }
}

