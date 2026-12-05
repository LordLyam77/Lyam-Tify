import SwiftUI

struct FloatingTabBarView: View {
    @Binding var selectedTab: LFTab

    var body: some View {
        HStack(spacing: 4) {
            ForEach(LFTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(.spring(response: LFConfig.springDuration, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        if tab == .brand, let logo = UIImage(named: "LyamTifyLogo") {
                            Image(uiImage: logo)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 22, height: 22)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .strokeBorder(isSelected ? Color.lfSoftHighlight : Color.white.opacity(0.35), lineWidth: 1)
                                )
                                .shadow(color: isSelected ? Color.lfSoftHighlight.opacity(0.85) : .clear, radius: 8)
                        } else {
                            Image(systemName: isSelected ? tab.activeSystemIcon : tab.systemIcon)
                                .font(.system(size: 19, weight: isSelected ? .semibold : .light))
                                .foregroundColor(isSelected ? .lfSoftHighlight : .lfIconInactive)
                                .shadow(color: isSelected ? Color.lfSoftHighlight.opacity(0.8) : .clear, radius: 8)
                        }

                        Text(tab.title)
                            .font(LFThemeFont.bodySans(size: 10.5, weight: isSelected ? .semibold : .medium))
                            .foregroundColor(isSelected ? .lfSoftHighlight : .lfTextSecondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.lfPrimaryAccent.opacity(0.28))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .strokeBorder(Color.lfSoftHighlight.opacity(0.35), lineWidth: 0.8)
                                )
                        }
                    }
                }
                .buttonStyle(LFSpringButtonStyle())
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .liquidGlass(cornerRadius: LFConfig.tabBarCornerRadius, heavy: true)
        .padding(.horizontal, 14)
    }
}
