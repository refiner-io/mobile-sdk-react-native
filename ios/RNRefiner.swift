import Foundation
import React
import RefinerSDK

@objc(RNRefiner)
public class RNRefiner: RCTEventEmitter {
    
    private let kRefinerOnBeforeShow = "onBeforeShow"
    private let kRefinerOnNavigation = "onNavigation"
    private let kRefinerOnShow = "onShow"
    private let kRefinerOnClose = "onClose"
    private let kRefinerOnDismiss = "onDismiss"
    private let kRefinerOnComplete = "onComplete"
    private let kRefinerOnError = "onError"
    
    private let kRefinerFormId = "formId"
    private let kRefinerFormConfig = "formConfig"
    private let kRefinerFormElement = "formElement"
    private let kRefinerProgress = "progress"
    private let kRefinerFormData = "formData"
    private let kRefinerMessage = "message"

    private var didInitialize = false

    public override func supportedEvents() -> [String]! {
        return [
            kRefinerOnBeforeShow,
            kRefinerOnNavigation,
            kRefinerOnShow,
            kRefinerOnClose,
            kRefinerOnDismiss,
            kRefinerOnComplete,
            kRefinerOnError
        ]
    }
    
    @objc
    public override static func requiresMainQueueSetup() -> Bool {
        return true
    }
    
    @objc
    public override static func moduleName() -> String! {
        return "RNRefiner"
    }
    
    // MARK: - Public Methods
    
    @objc(initialize:withDebugMode:)
    func initialize(_ projectId: String, debugMode: Bool) {
        // The native SDK is backed by a Kotlin/Native runtime whose async model and
        // network bring-up are anchored to the main run loop. Bridge methods are
        // dispatched on a background method queue, so the SDK must be brought up on the
        // main thread, and `Refiner.instance.initialize` must run *before* anything else
        // touches `Refiner.instance` (e.g. the callback closures) — otherwise the model
        // is accessed before initialization completes and no network sync ever fires.
        runOnMain { [weak self] in
            guard let self = self else { return }
            guard !self.didInitialize else { return }
            self.didInitialize = true

            Refiner.instance.initialize(projectId: projectId, debugMode: debugMode)
            self.registerCallbacks()
        }
    }
    
    @objc(setProject:)
    func setProject(_ projectId: String) {
        runOnMain { Refiner.instance.setProject(with: projectId) }
    }
    
    @objc(identifyUser:withUserTraits:withLocale:withSignature:withWriteOperation:)
    func identifyUser(_ userId: String?, userTraits: NSDictionary, locale: String?, signature: String?, writeOperation: String?) {
        runOnMain {
            // Convert NSDictionary to Swift Dictionary
            var userTraitsMap: [String: Any] = [:]
            for (key, value) in userTraits {
                if let stringKey = key as? String {
                    userTraitsMap[stringKey] = value
                }
            }

            let operation: Refiner.WriteOperation
            if let writeOp = writeOperation, !writeOp.isEmpty {
                operation = Refiner.WriteOperation(rawValue: writeOp) ?? .append
            } else {
                operation = .append
            }

            try? Refiner.instance.identifyUser(
                userId: userId,
                userTraits: userTraitsMap,
                locale: locale,
                signature: signature,
                writeOperation: operation.rawValue
            )
        }
    }
    
    @objc(setUser:withUserTraits:withLocale:withSignature:)
    func setUser(_ userId: String?, userTraits: NSDictionary?, locale: String?, signature: String?) {
        runOnMain {
            let userTraitsMap = userTraits?.toSwiftDictionary() ?? [:]
            try? Refiner.instance.setUser(userId: userId, userTraits: userTraitsMap, locale: locale, signature: signature)
        }
    }
    
    @objc
    func resetUser() {
        runOnMain { Refiner.instance.resetUser() }
    }

    @objc
    func disableClient() {
        runOnMain { Refiner.instance.disableClient() }
    }

    @objc
    func enableClient() {
        runOnMain { Refiner.instance.enableClient() }
    }
    
    @objc(trackEvent:)
    func trackEvent(_ eventName: String) {
        runOnMain { Refiner.instance.trackEvent(name: eventName) }
    }
    
    @objc(trackScreen:)
    func trackScreen(_ screenName: String) {
        runOnMain { Refiner.instance.trackScreen(name: screenName) }
    }
    
    @objc
    func ping() {
        runOnMain { Refiner.instance.ping() }
    }
    
    @objc(showForm:withForce:)
    func showForm(_ formUuid: String, force: Bool) {
        runOnMain {
            Refiner.instance.showForm(uuid: formUuid, force: force)
        }
    }
    
    @objc(dismissForm:)
    func dismissForm(_ formUuid: String) {
        runOnMain {
            Refiner.instance.dismissForm(uuid: formUuid)
        }
    }
    
    @objc(closeForm:)
    func closeForm(_ formUuid: String) {
        runOnMain {
            Refiner.instance.closeForm(uuid: formUuid)
        }
    }
    
    @objc(addToResponse:)
    func addToResponse(_ contextualData: NSDictionary?) {
        runOnMain {
            let contextualDataMap = contextualData?.toSwiftDictionary() ?? [:]
            Refiner.instance.addToResponse(data: contextualDataMap)
        }
    }
    
    @objc
    func startSession() {
        runOnMain { Refiner.instance.startSession() }
    }

    @objc(setLocale:)
    func setLocale(_ locale: String) {
        runOnMain { Refiner.instance.setLocale(locale) }
    }

    @objc(setCountry:)
    func setCountry(_ country: String) {
        runOnMain { Refiner.instance.setCountry(country) }
    }

    @objc(setColorScheme:)
    func setColorScheme(_ colorScheme: String) {
        runOnMain { Refiner.instance.setColorScheme(colorScheme) }
    }

    @objc(setAnonymousId:)
    func setAnonymousId(_ anonymousId: String) {
        runOnMain { Refiner.instance.setAnonymousId(anonymousId) }
    }
    
    // MARK: - Architecture Detection Methods
    
    @objc(getArchitectureInfo:rejecter:)
    func getArchitectureInfo(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        #if RCT_NEW_ARCH_ENABLED
            resolve(true)
        #else
            resolve(false)
        #endif
    }
    
    @objc(setArchitectureInfo:)
    func setArchitectureInfo(_ isNewArch: Bool) {
        // Store architecture info if needed for future use
        // Currently using compile-time detection, but this allows runtime override
    }
    
    @objc(detectArchitecture:rejecter:)
    func detectArchitecture(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        #if RCT_NEW_ARCH_ENABLED
            resolve(true)
        #else
            resolve(false)
        #endif
    }
    
    // MARK: - Deprecated Methods
    
    @objc(attachToResponse:)
    func attachToResponse(_ contextualData: [String: Any]?) {
        addToResponse(contextualData as NSDictionary?)
    }
    
    // MARK: - Event Emitter Methods
    
    @objc(addListener:)
    public override func addListener(_ eventName: String) {
        // Call super to properly register the listener with RCTEventEmitter
        super.addListener(eventName)
    }
    
    @objc(removeListeners:)
    public override func removeListeners(_ count: Double) {
        // Call super to properly remove listeners with RCTEventEmitter
        super.removeListeners(count)
    }
    
    // MARK: - Private Methods

    /// Every call into the SDK goes through here, so calls reach it in the order JS made them.
    /// Always asynchronous, even when already on the main thread: running inline would
    /// overtake calls that are still waiting.
    private func runOnMain(_ call: @escaping () -> Void) {
        DispatchQueue.main.async(execute: call)
    }
    
    private func registerCallbacks() {
        Refiner.instance.onBeforeShow = { [weak self] formId, formConfig in
            guard let self = self else { return }
            
            let configString = self.serializeToJSON(formConfig)
            let body: [String: Any] = [
                self.kRefinerFormId: formId,
                self.kRefinerFormConfig: configString
            ]
            self.emitEventInternal(self.kRefinerOnBeforeShow, body: body)
        }
        
        Refiner.instance.onNavigation = { [weak self] formId, formElement, progress in
            guard let self = self else { return }
            
            let elementString = self.serializeToJSON(formElement)
            let progressString = self.serializeToJSON(progress)
            let body: [String: Any] = [
                self.kRefinerFormId: formId,
                self.kRefinerFormElement: elementString,
                self.kRefinerProgress: progressString
            ]
            self.emitEventInternal(self.kRefinerOnNavigation, body: body)
        }
        
        Refiner.instance.onShow = { [weak self] formId in
            guard let self = self else { return }
            
            let body: [String: Any] = [
                self.kRefinerFormId: formId
            ]
            self.emitEventInternal(self.kRefinerOnShow, body: body)
        }
        
        Refiner.instance.onClose = { [weak self] formId in
            guard let self = self else { return }
            
            let body: [String: Any] = [
                self.kRefinerFormId: formId
            ]
            self.emitEventInternal(self.kRefinerOnClose, body: body)
        }
        
        Refiner.instance.onDismiss = { [weak self] formId in
            guard let self = self else { return }
            
            let body: [String: Any] = [
                self.kRefinerFormId: formId
            ]
            self.emitEventInternal(self.kRefinerOnDismiss, body: body)
        }
        
        Refiner.instance.onComplete = { [weak self] formId, formData in
            guard let self = self else { return }
            
            let dataString = self.serializeToJSON(formData)
            let body: [String: Any] = [
                self.kRefinerFormId: formId,
                self.kRefinerFormData: dataString
            ]
            self.emitEventInternal(self.kRefinerOnComplete, body: body)
        }
        
        Refiner.instance.onError = { [weak self] message in
            guard let self = self else { return }
            
            let body: [String: Any] = [
                self.kRefinerMessage: message
            ]
            self.emitEventInternal(self.kRefinerOnError, body: body)
        }
    }
    
    private func emitEventInternal(_ eventName: String, body: [String: Any]) {
        // Add a small delay to ensure JavaScript listeners are fully registered
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.sendEvent(withName: eventName, body: body)
        }
    }
    
    private func serializeToJSON(_ object: Any?) -> String {
        guard let object = object else { return "" }
        
        do {
            let data = try JSONSerialization.data(withJSONObject: object, options: [])
            return String(data: data, encoding: .utf8) ?? ""
        } catch {
            return ""
        }
    }
}

// Note: TurboModule extension is commented out for Expo compatibility
// The React Native interop layer will automatically wrap the legacy bridge
// implementation for New Architecture support
//
// #if RCT_NEW_ARCH_ENABLED
// // MARK: - TurboModule Support
// extension RNRefiner: NativeRNRefinerSpec {
//     ...
// }
// #endif

// MARK: - Extensions

extension NSDictionary {
    func toSwiftDictionary() -> [String: Any] {
        var result: [String: Any] = [:]
        for (key, value) in self {
            if let stringKey = key as? String {
                result[stringKey] = value
            }
        }
        return result
    }
}

extension Dictionary where Key == String, Value == Any {
    func toMutableMap() -> [String: Any] {
        return self
    }
} 