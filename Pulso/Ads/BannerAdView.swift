import GoogleMobileAds
import SwiftUI
import UIKit

enum AdConfig {
    static let bannerUnitID = "ca-app-pub-3940256099942544/2934735716"
}

struct BannerAdView: UIViewRepresentable {
    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        banner.adUnitID = AdConfig.bannerUnitID
        banner.rootViewController = UIApplication.shared.pulsoRootViewController
        banner.delegate = context.coordinator
        banner.load(Request())
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {
        if uiView.rootViewController == nil {
            uiView.rootViewController = UIApplication.shared.pulsoRootViewController
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            print("Anuncio de banner cargado")
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            print("No se pudo cargar el anuncio: \(error.localizedDescription)")
        }
    }
}

struct AdBannerSlot: View {
    var body: some View {
        VStack(spacing: 2) {
            Text("Publicidad")
                .font(.caption2)
                .foregroundStyle(Color.pulsoMuted)
            BannerAdView()
                .frame(width: 320, height: 50)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
        .padding(.bottom, 6)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("ad.banner")
    }
}

extension UIApplication {
    var pulsoRootViewController: UIViewController? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
    }
}
