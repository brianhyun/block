import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Customises the "blocked app" screen shown by iOS when the user
/// tries to open a blocked application.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {

    override func configuration(
        shielding application: Application
    ) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.1, green: 0.08, blue: 0.2, alpha: 0.95),
            icon: UIImage(systemName: "lock.shield.fill"),
            title: ShieldConfiguration.Label(
                text: "App Blocked",
                color: .white
            ),
            subtitle: ShieldConfiguration.Label(
                text: "This app is blocked during your focus session.",
                color: UIColor(white: 0.75, alpha: 1)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Go Back",
                color: .white
            ),
            primaryButtonBackgroundColor: UIColor(red: 0.43, green: 0.34, blue: 0.95, alpha: 1)
        )
    }

    override func configuration(
        shielding application: Application,
        in category: ActivityCategory
    ) -> ShieldConfiguration {
        configuration(shielding: application)
    }

    override func configuration(
        shielding webDomain: WebDomain
    ) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.1, green: 0.08, blue: 0.2, alpha: 0.95),
            icon: UIImage(systemName: "lock.shield.fill"),
            title: ShieldConfiguration.Label(
                text: "Website Blocked",
                color: .white
            ),
            subtitle: ShieldConfiguration.Label(
                text: "This site is blocked during your focus session.",
                color: UIColor(white: 0.75, alpha: 1)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Go Back",
                color: .white
            ),
            primaryButtonBackgroundColor: UIColor(red: 0.43, green: 0.34, blue: 0.95, alpha: 1)
        )
    }
}
