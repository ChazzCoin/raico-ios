//
//  VsiDiscloseGroup.swift
//  VSI
//
//  Created by Charles Romeo on 7/28/25.
//

import SwiftUI

struct VsiDisclosureGroup<Content: View>: View {
    let title: String
    let icon: String
    let content: () -> Content
    @State var isExpanded: Bool = false
    var body: some View {
        DisclosureGroup(
            isExpanded: $isExpanded,
            content: {
                VStack(alignment: .leading, spacing: 14) {
                    content()
                }
                .padding(.top, 2)
                .padding(.bottom, 14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            },
            label: {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [Color(.systemGray6), Color(.systemBackground)]),
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                            .shadow(color: .black.opacity(0.05), radius: 4, x: 1, y: 2)
                        Image(systemName: icon)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.linearGradient(
                                colors: [Color.accentColor, Color.blue.opacity(0.7)],
                                startPoint: .top, endPoint: .bottom
                            ))
                    }
                    .frame(width: 36, height: 36)
                    .shadow(color: Color.accentColor.opacity(0.12), radius: 8, x: 0, y: 6)

                    Text(title)
                        .font(.title3.bold())
                        .foregroundColor(.primary)
                        .shadow(color: Color.primary.opacity(0.02), radius: 1, x: 0, y: 1)

                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10)
//                .padding(.horizontal, 8)
                .contentShape(Rectangle())
            }
        )
        .accentColor(.blue)
        .padding(8)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(.systemBackground),
                                Color(.secondarySystemBackground).opacity(0.7)
                            ]),
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
                    .blur(radius: 0.3)
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color(.systemGray4).opacity(0.22), lineWidth: 0.9)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.accentColor.opacity(isExpanded ? 0.28 : 0.09), lineWidth: 2)
                .blur(radius: 0.2)
        )
        .animation(.spring(response: 0.5, dampingFraction: 0.82), value: isExpanded)
        .shadow(color: Color(.systemGray4).opacity(0.06), radius: 8, x: 0, y: 2)
    }
}


struct StunningDisclosureGroup<Content: View>: View {
    let title: String
    @Binding var isExpanded: Bool
    let icon: String
    let content: () -> Content

    var body: some View {
        DisclosureGroup(
            isExpanded: $isExpanded,
            content: {
                VStack(alignment: .leading, spacing: 14) {
                    content()
                }
                .padding(.top, 2)
                .padding(.bottom, 14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            },
            label: {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [Color(.systemGray6), Color(.systemBackground)]),
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                            .shadow(color: .black.opacity(0.05), radius: 4, x: 1, y: 2)
                        Image(systemName: icon)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.linearGradient(
                                colors: [Color.accentColor, Color.blue.opacity(0.7)],
                                startPoint: .top, endPoint: .bottom
                            ))
                    }
                    .frame(width: 36, height: 36)
                    .shadow(color: Color.accentColor.opacity(0.12), radius: 8, x: 0, y: 6)

                    Text(title)
                        .font(.title3.bold())
                        .foregroundColor(.primary)
                        .shadow(color: Color.primary.opacity(0.02), radius: 1, x: 0, y: 1)

                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 8)
                .contentShape(Rectangle())
            }
        )
        .accentColor(.blue)
        .padding(8)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(.systemBackground),
                                Color(.secondarySystemBackground).opacity(0.7)
                            ]),
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
                    .blur(radius: 0.3)
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color(.systemGray4).opacity(0.22), lineWidth: 0.9)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.accentColor.opacity(isExpanded ? 0.28 : 0.09), lineWidth: 2)
                .blur(radius: 0.2)
        )
        .animation(.spring(response: 0.5, dampingFraction: 0.82), value: isExpanded)
        .shadow(color: Color(.systemGray4).opacity(0.06), radius: 8, x: 0, y: 2)
    }
}
