//
//  SocialAuthManager.swift
//  swing
//
//  Unified social login manager backed by official WeChat, Weibo, and QQ SDKs
//  with Universal Links support.
//

import Foundation
import UIKit

enum SocialAuthError: LocalizedError {
    case notInstalled(String)
    case cancelled
    case failed(String)

    var errorDescription: String? {
        switch self {
        case .notInstalled(let appName):
            return "未安装\(appName)，请使用其他方式"
        case .cancelled:
            return "已取消授权"
        case .failed(let message):
            return message
        }
    }
}

struct SocialAuthConfig {
    static let wechatUniversalLink = "https://api.poetryun.com/ul/"
    static let weiboUniversalLink = "https://api.poetryun.com/ul/"
    static let qqUniversalLink = "https://api.poetryun.com/qq_conn/\(Share.QQAppID)/"
}

class SocialAuthManager: NSObject {
    static let shared = SocialAuthManager()

    typealias AuthCompletion = (Result<[String: String], SocialAuthError>) -> Void

    private var tencentOAuth: TencentOAuth?
    private var activeProvider: ShareTarget?
    private var pendingCompletion: AuthCompletion?
    private var wechatAuthState: String?

    private override init() {
        super.init()
    }

    func setup() {
        WXApi.registerApp(Share.WXAppID, universalLink: SocialAuthConfig.wechatUniversalLink)
        WeiboSDK.registerApp(Share.WeiboAppID, universalLink: SocialAuthConfig.weiboUniversalLink)
        tencentOAuth = TencentOAuth(
            appId: Share.QQAppID,
            enableUniveralLink: true,
            universalLink: SocialAuthConfig.qqUniversalLink,
            delegate: self
        )
    }

    var isWeChatInstalled: Bool {
        return WXApi.isWXAppInstalled()
    }

    var isWeiboInstalled: Bool {
        return WeiboSDK.isWeiboAppInstalled()
    }

    var isQQInstalled: Bool {
        return TencentOAuth.iphoneQQInstalled() || TencentOAuth.iphoneTIMInstalled()
    }

    func shouldShowLoginButton(for target: ShareTarget) -> Bool {
        if target == .Apple {
            return true
        }
        #if targetEnvironment(simulator)
        return true
        #else
        switch target {
        case .Weixin:
            return isWeChatInstalled
        case .Weibo:
            return isWeiboInstalled
        case .QQ:
            return isQQInstalled
        default:
            return false
        }
        #endif
    }

    // MARK: - Auth Entry Points

    func loginWithWeChat(from viewController: UIViewController, completion: @escaping AuthCompletion) {
        guard isWeChatInstalled else {
            completion(.failure(.notInstalled("微信")))
            return
        }

        let state = "swing_wx_\(UUID().uuidString)"
        beginAuth(provider: .Weixin, completion: completion)
        wechatAuthState = state

        let req = SendAuthReq()
        req.scope = "snsapi_userinfo"
        req.state = state

        WXApi.sendAuthReq(req, viewController: viewController, delegate: self) { [weak self] success in
            if !success {
                self?.finishAuth(with: .failure(.failed("无法调起微信授权，请重试")))
            }
        }
    }

    func loginWithWeibo(completion: @escaping AuthCompletion) {
        guard isWeiboInstalled else {
            completion(.failure(.notInstalled("微博")))
            return
        }

        beginAuth(provider: .Weibo, completion: completion)

        let request = WBAuthorizeRequest()
        request.redirectURI = Share.WeiboRedirectURI
        request.scope = "all"
        request.shouldShowWebViewForAuthIfCannotSSO = true

        WeiboSDK.send(request) { [weak self] success in
            if !success {
                self?.finishAuth(with: .failure(.failed("无法调起微博授权，请重试")))
            }
        }
    }

    func loginWithQQ(completion: @escaping AuthCompletion) {
        guard isQQInstalled else {
            completion(.failure(.notInstalled("QQ")))
            return
        }

        if tencentOAuth == nil {
            tencentOAuth = TencentOAuth(
                appId: Share.QQAppID,
                enableUniveralLink: true,
                universalLink: SocialAuthConfig.qqUniversalLink,
                delegate: self
            )
        }

        beginAuth(provider: .QQ, completion: completion)

        let permissions = [
            kOPEN_PERMISSION_GET_USER_INFO,
            kOPEN_PERMISSION_GET_SIMPLE_USER_INFO
        ]
        let started = tencentOAuth?.authorize(permissions) ?? false
        if !started {
            finishAuth(with: .failure(.failed("无法调起QQ授权，请重试")))
        }
    }

    // MARK: - AppDelegate Callbacks

    func handleOpenURL(_ url: URL) -> Bool {
        guard let provider = activeProvider else {
            return false
        }

        switch provider {
        case .Weixin:
            if url.scheme == Share.WXAppID {
                return WXApi.handleOpen(url, delegate: self)
            }
        case .Weibo:
            if url.scheme == "wb\(Share.WeiboAppID)" {
                return WeiboSDK.handleOpen(url, delegate: self)
            }
        case .QQ:
            if TencentOAuth.canHandleOpen(url) {
                return TencentOAuth.handleOpen(url)
            }
        default:
            break
        }
        return false
    }

    func handleUniversalLink(_ userActivity: NSUserActivity) -> Bool {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb else {
            return false
        }

        if WXApi.handleOpenUniversalLink(userActivity, delegate: self) {
            return true
        }
        if WeiboSDK.handleOpenUniversalLink(userActivity, delegate: self) {
            return true
        }
        if let webpageURL = userActivity.webpageURL, TencentOAuth.canHandleUniversalLink(webpageURL) {
            return TencentOAuth.handleUniversalLink(webpageURL)
        }
        return false
    }

    // MARK: - State Helpers

    private func beginAuth(provider: ShareTarget, completion: @escaping AuthCompletion) {
        activeProvider = provider
        pendingCompletion = completion
        wechatAuthState = nil
    }

    private func finishAuth(with result: Result<[String: String], SocialAuthError>) {
        let completion = pendingCompletion
        activeProvider = nil
        pendingCompletion = nil
        wechatAuthState = nil

        guard let completion = completion else { return }
        if Thread.isMainThread {
            completion(result)
        } else {
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }
}

// MARK: - WXApiDelegate

extension SocialAuthManager: WXApiDelegate {
    func onReq(_ req: BaseReq) {}

    func onResp(_ resp: BaseResp) {
        guard let authResp = resp as? SendAuthResp else {
            return
        }
        if let expectedState = wechatAuthState, let returnedState = authResp.state, returnedState != expectedState {
            finishAuth(with: .failure(.failed("微信授权状态校验失败")))
            return
        }

        switch authResp.errCode {
        case WXSuccess.rawValue:
            guard let code = authResp.code, !code.isEmpty else {
                finishAuth(with: .failure(.failed("未获取到微信授权码")))
                return
            }
            finishAuth(with: .success(["code": code]))
        case WXErrCodeUserCancel.rawValue:
            finishAuth(with: .failure(.cancelled))
        case WXErrCodeAuthDeny.rawValue:
            finishAuth(with: .failure(.failed("微信授权被拒绝")))
        default:
            let message = authResp.errStr.isEmpty ? "微信登录失败，试试其他方式" : authResp.errStr
            finishAuth(with: .failure(.failed(message)))
        }
    }
}

// MARK: - WeiboSDKDelegate

extension SocialAuthManager: WeiboSDKDelegate {
    func didReceiveWeiboRequest(_ request: WBBaseRequest?) {}

    func didReceiveWeiboResponse(_ response: WBBaseResponse?) {
        guard let authResp = response as? WBAuthorizeResponse else {
            return
        }

        switch authResp.statusCode {
        case .success:
            guard let userID = authResp.userID, !userID.isEmpty,
                  let accessToken = authResp.accessToken, !accessToken.isEmpty else {
                finishAuth(with: .failure(.failed("未获取到微博授权信息")))
                return
            }
            finishAuth(with: .success([
                "userID": userID,
                "accessToken": accessToken
            ]))
        case .userCancel:
            finishAuth(with: .failure(.cancelled))
        case .authDeny:
            finishAuth(with: .failure(.failed("微博授权被拒绝")))
        default:
            finishAuth(with: .failure(.failed("微博登录失败，试试其他方式")))
        }
    }
}

// MARK: - TencentSessionDelegate

extension SocialAuthManager: TencentSessionDelegate {
    func tencentDidLogin() {
        guard let oauth = tencentOAuth,
              let openId = oauth.openId, !openId.isEmpty,
              let accessToken = oauth.accessToken, !accessToken.isEmpty else {
            finishAuth(with: .failure(.failed("未获取到QQ授权信息")))
            return
        }
        finishAuth(with: .success([
            "openid": openId,
            "access_token": accessToken
        ]))
    }

    func tencentDidNotLogin(_ cancelled: Bool) {
        if cancelled {
            finishAuth(with: .failure(.cancelled))
        } else {
            finishAuth(with: .failure(.failed("QQ登录失败，试试其他方式")))
        }
    }

    func tencentDidNotNetWork() {
        finishAuth(with: .failure(.failed("网络连接异常，请检查网络后重试")))
    }
}
