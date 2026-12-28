//
//  CASMolocoNativeAd.swift
//  CASMoloco
//
//  Copyright © 2026 CleverAdsSolutions LTD, CAS.AI. All rights reserved.
//

import CleverAdsSolutions
import MolocoSDK
import UIKit

final class CASMolocoNativeAd: MediationNativeAdContent, MolocoNativeAdDelegate {

    private let nativeAd: MolocoNativeAd
    private let molocoAssets: MolocoNativeAdAssests

    init(nativeAd: MolocoNativeAd, assets: MolocoNativeAdAssests) {
        self.nativeAd = nativeAd
        self.molocoAssets = assets
        super.init()
        nativeAd.delegate = self
    }

    override func destroy() {
        super.destroy()
        nativeAd.delegate = nil
        nativeAd.destroy()
    }

    // MARK: - Assets

    override var headline: String? { molocoAssets.title }
    override var body: String? { molocoAssets.description }
    override var callToAction: String? { molocoAssets.ctaTitle }
    override var advertiser: String? { molocoAssets.sponsorText }
    override var icon: UIImage? { molocoAssets.appIcon }
    override var starRating: NSNumber? { molocoAssets.rating as NSNumber }
    override var hasVideoContent: Bool { molocoAssets.videoView != nil }

    // MARK: - Media

    override func createMediaContent(frame: CGRect) -> UIView? {
        // Since Moloco SDK 4.13.0 image ads have no mainImage: the image is rendered
        // by the SDK mediaView, which also contains the Moloco ad badge.
        // Video ads still provide videoView (Moloco docs: videoView ?? mediaView).
        if let mediaView = molocoAssets.videoView ?? molocoAssets.mediaView {
            mediaView.frame = frame
            return mediaView
        }
        return nil
    }

    // MARK: - Render

    override func didRender(
        in view: UIView,
        assets: NativeAdAssetViews,
        delegate: MediationAdDelegate
    ) {
        overrideClickHandling(for: assets.clickableViews)
        nativeAd.handleImpression()
    }

    override func performUserClick(on assetView: UIView?) {
        nativeAd.handleClick()
    }

    // MARK: - MolocoNativeAdDelegate

    func didHandleImpression(ad: MolocoAd) {
        delegate?.didRecordAdImpression(self)
    }

    func didHandleClick(ad: MolocoAd) {
        delegate?.didRecordClickAd(self)
    }

    func failToShow(ad: MolocoAd, with error: Error?) {
        delegate?.didFailToPresentAd(self, error: CASErrorFromMoloco(error))
    }

    func didLoad(ad: MolocoAd) {}
    func failToLoad(ad: MolocoAd, with error: Error?) {}
    func didShow(ad: MolocoAd) {}
    func didClick(on ad: MolocoAd) {}
    func didHide(ad: MolocoAd) {}
}
