import SwiftUI

/// Main menu with 3 options: View, Test, Record + Settings access
struct MainMenuView: View {
    @Environment(AppRouter.self) private var router
    @Environment(LanguageService.self) private var lang
    @Environment(SessionContext.self) private var sessionContext

    var body: some View {
        GeometryReader { geometry in
            let isCompact = geometry.size.width < geometry.size.height

            VStack(spacing: 0) {
                // Top bar with settings
                HStack {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text("IoS Scale")
                            .font(Typography.title)
                            .foregroundStyle(.primary)
                        Text("\(lang.s.welcomeMessage), \(sessionContext.displayCode)")
                            .font(Typography.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {
                        router.navigate(to: .settings)
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                            .padding(Spacing.sm)
                            .background(
                                Circle()
                                    .fill(.ultraThinMaterial)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.lg)

                Spacer()

                // Menu cards — vertical in portrait, horizontal in landscape
                if isCompact {
                    VStack(spacing: Spacing.md) {
                        menuCards(compact: true)
                    }
                    .padding(.horizontal, Spacing.xl)
                } else {
                    HStack(spacing: Spacing.xl) {
                        menuCards(compact: false)
                    }
                    .padding(.horizontal, Spacing.xxl)
                }

                Spacer()
            }
        }
        .gradientBackground()
    }

    @ViewBuilder
    private func menuCards(compact: Bool) -> some View {
        MenuCard(
            title: lang.s.viewTitle,
            subtitle: lang.s.viewSubtitle,
            icon: "eye",
            accentColor: ColorPalette.accent,
            compact: compact
        ) {
            router.navigate(to: .view)
        }

        MenuCard(
            title: lang.s.testTitle,
            subtitle: lang.s.testSubtitle,
            icon: "testtube.2",
            accentColor: ColorPalette.accentLight,
            compact: compact
        ) {
            router.navigate(to: .test)
        }

        MenuCard(
            title: lang.s.recordTitle,
            subtitle: lang.s.recordSubtitle,
            icon: "record.circle",
            accentColor: ColorPalette.accentDark,
            compact: compact
        ) {
            router.navigate(to: .record)
        }
    }
}

// MARK: - Menu Card

private struct MenuCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let accentColor: Color
    let compact: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SoberCardView {
                if compact {
                    // Portrait: horizontal row layout
                    HStack(spacing: Spacing.lg) {
                        Image(systemName: icon)
                            .font(.system(size: 28))
                            .foregroundStyle(accentColor)
                            .frame(width: 44)

                        VStack(alignment: .leading, spacing: Spacing.xxs) {
                            Text(title)
                                .font(Typography.title2)
                                .foregroundStyle(.primary)

                            Text(subtitle)
                                .font(Typography.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.body)
                            .foregroundStyle(.tertiary)
                    }
                } else {
                    // Landscape: tall card layout
                    VStack(spacing: Spacing.lg) {
                        Image(systemName: icon)
                            .font(.system(size: 44))
                            .foregroundStyle(accentColor)

                        VStack(spacing: Spacing.xxs) {
                            Text(title)
                                .font(Typography.title2)
                                .foregroundStyle(.primary)

                            Text(subtitle)
                                .font(Typography.caption)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                        }
                    }
                    .frame(width: LayoutConstants.menuCardWidth, height: LayoutConstants.menuCardHeight)
                }
            }
        }
        .buttonStyle(MenuCardButtonStyle())
    }
}

// MARK: - Button Style

private struct MenuCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    MainMenuView()
        .environment(AppRouter())
        .environment(LanguageService())
        .environment(SessionContext())
}
