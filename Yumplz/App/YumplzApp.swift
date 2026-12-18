import SwiftUI
import SwiftData

@main
struct YumplzApp: App {
    // Mirror the appearance key so YumplzApp can apply the color scheme
    // without owning the full UserPreferencesStore.
    @AppStorage("com.abhishekbiju.yumplz.appearancePreference")
    private var appearanceRaw: String = "system"

    private var preferredColorScheme: ColorScheme? {
        switch appearanceRaw {
        case "light": .light
        case "dark":  .dark
        default:       nil
        }
    }

    var body: some Scene {
        WindowGroup {
            switch appModelContainer {
            case .success(let container):
                RootView()
                    .modelContainer(container)
                    .preferredColorScheme(preferredColorScheme)
            case .failure:
                ContentUnavailableView(
                    "暂时无法打开本地食谱库",
                    systemImage: "externaldrive.badge.exclamationmark",
                    description: Text("请检查设备剩余空间并重新打开应用。为保护本地数据，请勿卸载应用。")
                )
            }
        }
    }
}

/// All domain entities. Order doesn't matter; SwiftData walks relationships.
private let appSchema: [any PersistentModel.Type] = [
    User.self,
    Recipe.self,
    Ingredient.self,
    Step.self,
    RecipeCollection.self,
    PlannedMeal.self,
    GroceryList.self,
    GroceryItem.self,
]

/// True when Xcode launched this binary as a unit-test host (`TEST_HOST`).
private var isRunningUnderXCTest: Bool {
    ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
}

@MainActor
private let appModelContainer: Result<ModelContainer, Error> = Result {
    let schema = Schema(appSchema)
    // Never replace an unreadable user database with an empty store.
    let config = ModelConfiguration(
        "yumplz",
        schema: schema,
        isStoredInMemoryOnly: isRunningUnderXCTest
    )
    return try ModelContainer(for: schema, configurations: [config])
}
