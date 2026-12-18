#if canImport(UIKit)
    import UIKit
    import Foundation

    import AppsOnAir_Core

    class RemarkController: UIViewController {

        //MARK: - @IBOutlets
        @IBOutlet weak var navView: UIView!
        @IBOutlet weak var statusView: UIView!
        @IBOutlet weak var navTitle: UILabel!
        @IBOutlet weak var btnNavClose: UIButton!

        @IBOutlet weak var lblTicketType: UILabel!
        @IBOutlet weak var dropDownTitle: UILabel!
        @IBOutlet weak var dropDown: UIButton!

        @IBOutlet weak var lblDescription: UILabel!
        @IBOutlet weak var txtDescription: UITextView!
        @IBOutlet weak var descriptionCharLimit: UILabel!

        @IBOutlet weak var lblAppsOnAir: UILabel!

        @IBOutlet weak var clView: UICollectionView!

        @IBOutlet weak var clViewHeight: NSLayoutConstraint!

        @IBOutlet weak var btnSubmit: UIButton!

        //MARK: - Declarations
        var appBarBackgroundColor: String?
        var appBarTitleColor: String?
        var appBarTitleText: String?

        var pageBackgroundColor: String?

        var lblTicketText: String?

        var dropDownArrowColor: UIColor?
        var arrowSize: CGFloat?
        var arrowColor: UIColor?

        var descriptionLabelText: String?
        var txtDescriptionHintText: String?
        var txtDescriptionCharLimit: Int = 255
        var descriptionHintText = "Add description here.."

        var raduis: CGFloat?
        var labelColor: String?
        var inputTextColor: String?
        var hintColor: String?

        var buttonText: String?
        var buttonTextColor: String?
        var buttonBackgroundColor: String?

        let ticketType = ["Improvement suggestion", "Bug report"]
        var selectedTicketTypeIndex = 0 {
            didSet { self.updateTicketTypeMenu() }
        }
        var selectedImage: [UIImage]? = []

        // Loader
        var activityIndicator: UIActivityIndicatorView = {
            let indicator = UIActivityIndicatorView()
            indicator.color = .white  // White loader on dark background
            indicator.translatesAutoresizingMaskIntoConstraints = false
            return indicator
        }()

        //overlay view for loader for disable another View
        var overlayView: UIView = {
            let view = UIView()
            view.backgroundColor = UIColor(white: 0, alpha: 0.5)  // Semi-transparent background
            view.translatesAutoresizingMaskIntoConstraints = false
            return view
        }()

        //MARK: - View Methods
        override func viewDidLoad() {
            super.viewDidLoad()
            self.view.backgroundColor =
                UIColor.init(hex: pageBackgroundColor) ?? sColorPrimaryThemeLight

            self.navView.addShadow()
            self.navView.backgroundColor =
                UIColor.init(hex: appBarBackgroundColor) ?? sColorPrimaryThemeLight
            self.statusView.backgroundColor =
                UIColor.init(hex: appBarBackgroundColor) ?? sColorPrimaryThemeLight

            self.navTitle.textColor = UIColor.init(hex: appBarTitleColor) ?? sColorTextBlack
            self.navTitle.text = appBarTitleText ?? "Add Remark"

            self.btnNavClose.setTitle("", for: .normal)
            self.btnNavClose.addTarget(
                self, action: #selector(self.btnClose(_:)), for: .touchUpInside)

            self.dropDownTitle.text = lblTicketText ?? "Remark Type"
            self.lblTicketType.textColor = UIColor.init(hex: labelColor) ?? sColorTextLightGray

            self.setupTicketTypeDropDown()

            self.lblDescription.text = descriptionLabelText ?? "Description"
            self.lblDescription.textColor = UIColor.init(hex: labelColor) ?? sColorTextLightGray

            self.descriptionCharLimit.text = "0/\(txtDescriptionCharLimit)"
            self.descriptionCharLimit.textColor = UIColor.init(hex: labelColor) ?? sColorTextBlack

            self.txtDescription.addCornerRadius(raduis: raduis)
            self.txtDescription.delegate = self
            self.setupKeyboardDismissal()
            self.txtDescription.backgroundColor = sColorWhite
            self.txtDescription.text = txtDescriptionHintText ?? descriptionHintText
            self.txtDescription.attributedText = NSAttributedString(
                string: txtDescriptionHintText ?? descriptionHintText,
                attributes: [
                    NSAttributedString.Key.foregroundColor: UIColor.init(hex: hintColor)
                        ?? sColorTextLightGray
                ])

            let layout = UICollectionViewFlowLayout()
            layout.sectionInset = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
            layout.scrollDirection = .horizontal

            lblAppsOnAir.text = "We run on AppsOnAir"
            lblAppsOnAir.textColor = sColorTextPrimary

            clViewHeight.constant = screenHeight * 0.024
            clView?.collectionViewLayout = layout

            let bundle = Bundle.remarkBundle
            clView?.register(
                UINib(nibName: "ImageViewCell", bundle: bundle),
                forCellWithReuseIdentifier: "ImageViewCell")
            clView?.register(
                UINib(nibName: "AddImageCVCell", bundle: bundle),
                forCellWithReuseIdentifier: "AddImageCVCell")

            clView.delegate = self
            clView.dataSource = self
            clView.layoutIfNeeded()
            clView.reloadData()

            btnSubmit.backgroundColor =
                UIColor.init(hex: buttonBackgroundColor) ?? sColorPrimaryThemeDark
            btnSubmit.setTitleColor(
                UIColor.init(hex: buttonTextColor) ?? sColorTextWhite, for: .normal)
            btnSubmit.setTitle(buttonText ?? "Submit", for: .normal)
            btnSubmit.addShadow()
            btnSubmit.addCornerRadius(color: sColorClear, raduis: raduis)
            btnSubmit.addTarget(self, action: #selector(btnSubmit(_:)), for: .touchUpInside)
            setupActivityIndicatorAndOverlay()
        }

        //MARK: - Action Methods
        @objc func btnClose(_ sender: UIButton) {
            view.endEditing(true)
            self.dismissController()
        }

        @objc func removeSnapshot(_ sender: UIButton) {
            selectedImage?.remove(at: sender.tag)
            clView.reloadData()
        }

        // Function to set up the overlay and loader in the XIB view
        func setupActivityIndicatorAndOverlay() {
            // Add overlay to the main view
            view.addSubview(overlayView)
            // Add activity indicator to the overlay
            overlayView.addSubview(activityIndicator)
            // Constrain the overlay to cover the whole screen
            NSLayoutConstraint.activate([
                overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                overlayView.topAnchor.constraint(equalTo: view.topAnchor),
                overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            ])
            // Center the activity indicator within the overlay
            NSLayoutConstraint.activate([
                activityIndicator.centerXAnchor.constraint(equalTo: overlayView.centerXAnchor),
                activityIndicator.centerYAnchor.constraint(equalTo: overlayView.centerYAnchor),
            ])
            // Initially hide the overlay and loader
            overlayView.isHidden = true
        }

        // Function to show the loader and block the UI
        @objc func showLoader() {
            overlayView.isHidden = false
            activityIndicator.startAnimating()  // Start animating the loader
        }

        // Function to hide the loader and unblock the UI
        @objc func hideLoader() {
            overlayView.isHidden = true
            activityIndicator.stopAnimating()  // Stop animating the loader
        }

        //failure toast
        @objc func failureToast(isNetworkError: Bool = false) {
            self.showToast(message: isNetworkError ? errorNetwork : errorSomethingWentWrong) {
                success in
                if success {
                    self.hideLoader()
                }
            }
        }

        @objc func dismissController() {
            NotificationCenter.default.post(
                name: NSNotification.Name("visibilityChanges"), object: nil,
                userInfo: ["isPresented": false])
            // reset once dismissed, so the next shake can open the remark flow again
            // even if another library breaks the viewDidDisappear hook
            self.dismiss(animated: true) {
                isFeedbackInProgress = false
            }
        }

        @objc private func getPodVersion(isAppLink: Bool = false, isAppSync: Bool = false) -> String
        {
            // Determine SDK name
            let sdkName: String
            if isAppLink {
                sdkName = "AppsOnAir-AppLink"
            } else if isAppSync {
                sdkName = "AppsOnAir-AppSync"
            } else {
                sdkName = "AppsOnAir-AppRemark"
            }

            // Fetch version
            let version = SdkManager.shared.getVersion(for: sdkName)
                .trimmingCharacters(in: .whitespacesAndNewlines)

            // Return empty string if missing
            if version.isEmpty {
                Logger.logInternal("⚠️ Version not found for \(sdkName)")
                return ""
            }

            Logger.logInternal("✅ Version (\(sdkName)): \(version)")
            return version
        }

        @objc func btnSubmit(_ sender: UIButton) {
            showLoader()
            view.endEditing(true)

            let appService = AppRemarkService.shared

            let appsOnAirAppId = appService.appsOnAirCore.appId
            //Check internet connectivity
            if (AppRemarkService.shared.appsOnAirCore.isNetworkConnected ?? false)
                && !(appsOnAirAppId.isEmpty)
            {

                let dispatchGroup = DispatchGroup()

                //Remark screenData from BE
                var feedBackScreenShotData: [NSDictionary] = []

                //Loop of multiple images upload
                for index in 0..<(selectedImage?.count ?? 0) {
                    // Enter the dispatch group before starting each API call
                    dispatchGroup.enter()

                    //File name
                    let epochTimeInMilliseconds = Int(Date().timeIntervalSince1970 * 1000)
                    Logger.logInternal("\(echoTime) \(epochTimeInMilliseconds)")
                    let fullFileName =
                        "\((Bundle.main.appName ?? "").isEmpty ? "" : "\(Bundle.main.appName ?? "")_")\(epochTimeInMilliseconds)"
                    let fileType = "image/\(selectedImage?[index].getFileType() ?? "")"

                    // convert image bytes into MB for BackEnd
                    let imageSizeInBytes = Double(
                        self.selectedImage?[index].getImageSize()?.count ?? 0)
                    let imageSizeInMB = imageSizeInBytes / (1024.0 * 1024.0)
                    let imageSize = String(format: "%.2f", imageSizeInMB)

                    let imageData: NSDictionary = [
                        "data": [
                            "fileName": fullFileName,
                            "fileType": fileType,
                            "appId": appsOnAirAppId,
                            "fileSize": imageSizeInBytes,
                        ]
                    ]

                    //Api of getSignIn
                    RemarkApiService.apiGetSignInURL(apiGetSignInPassData: imageData) {
                        signInData in
                        guard
                            let dataDict = signInData["data"] as? NSDictionary,
                            let statusCode = signInData["status"] as? String,
                            statusCode == "SUCCESS",
                            let signInUploadUrl = dataDict["signedURL"] as? String,
                            let signInURL = dataDict["fileUrl"] as? String
                        else {
                            Logger.logInternal("signInData \(signInData)")
                            //                        if((signInData["statusCode"] as? Int) == 403){
                            let feedBackReponse = [
                                "status": APIStatus.failure.rawValue,
                                "message": signInData["message"] as? String
                                    ?? errorSomethingWentWrong,
                            ]
                            //                        }
                            self.failureToast()
                            AppRemarkService.shared.remarkResponse = feedBackReponse
                            return
                        }

                        RemarkApiService.apiUploadImage(
                            image: self.selectedImage?[index] ?? UIImage(), signUrl: signInUploadUrl
                        ) { value in
                            if value {
                                feedBackScreenShotData.append([
                                    "key": signInURL, "fileType": fileType, "size": imageSize,
                                ])
                                dispatchGroup.leave()
                            } else {
                                let feedBackReponse = [
                                    "status": APIStatus.failure.rawValue,
                                    "message": errorSomethingWentWrong,
                                ]
                                self.failureToast()
                                AppRemarkService.shared.remarkResponse = feedBackReponse
                                return
                            }
                        }
                    }
                }
                //Call after the all image are uploaded
                dispatchGroup.notify(queue: .main) {
                    var systemInfo: [String: Any] = [:]

                    // Step 1: Enter dispatchGroup to handle async call
                    dispatchGroup.enter()

                    // Step 2: Get Device Info asynchronously
                    AppRemarkService.shared.appsOnAirCore.getDeviceInfo(additionalInfo: [
                        "appRemarkVersion": self.getPodVersion(),
                        "appLinkVersion": self.getPodVersion(isAppLink: true),
                        "appSyncVersion": self.getPodVersion(isAppSync: true),
                    ]) { deviceInfo in
                        var deviceDetails = (deviceInfo["deviceInfo"] as? [String: Any]) ?? [:]
                        let appPermission: [String: String] =
                            AdditionalDeviceInfo.permissionsInfo() as [String: String]
                        deviceDetails.merge([
                            "app_permissions": appPermission.isEmpty ? NSNull() : appPermission,
                            "locale": AdditionalDeviceInfo.fetchLocaleDetails(),
                            "fontScale": AdditionalDeviceInfo.fetchFontScale(),
                            "installVendor": AdditionalDeviceInfo.fetchInstallVendor(),
                            "biometricInfo": AdditionalDeviceInfo.fetchBiometryInfo(),
                            "externalReferenceId": AdditionalDeviceInfo.fetchDeviceIdentifier(),
                            "themeMode": AdditionalDeviceInfo.fetchThemeMode(),
                        ]) { _, new in new }

                        let appInfo = (deviceInfo["appInfo"] as? [String: Any]) ?? [:]

                        systemInfo.merge(deviceDetails) { _, new in new }
                        systemInfo.merge(appInfo) { _, new in new }
                        dispatchGroup.leave()  // Leave the group after device info is fetched
                    }

                    // Wait for the async call to finish before proceeding
                    dispatchGroup.notify(queue: .main) {
                        Logger.logInternal("\(systemInfo)")
                        let remarkType: RemarkType =
                            (self.selectedTicketTypeIndex == 0) ? .suggestion : .bug
                        let userDescription = self.txtDescription.text.trimmingCharacters(
                            in: .whitespacesAndNewlines)
                        let description =
                            ([self.txtDescriptionHintText, self.descriptionHintText].contains(
                                userDescription) || userDescription.isEmpty) ? "" : userDescription

                        let apiData: [String: Any] = [
                            "additionalMetadata": AppRemarkService.shared.additionalParams ?? [:],
                            "attachments": feedBackScreenShotData,
                            "description": description,
                            "deviceInfo": systemInfo,
                            "type": remarkType.rawValue,
                        ]

                        let appId: NSDictionary = [
                            "appId": AppRemarkService.shared.appsOnAirCore.appId
                        ]
                        let apiPassingData: NSDictionary = [
                            "where": appId,
                            "data": apiData,
                        ]

                        Logger.logInternal("\(apiData): \(apiPassingData)")

                        // Make the API call to create a remark
                        // Make the API call to create a remark
                        RemarkApiService.apiAddRemark(apiPassData: apiPassingData) { feedBackInfo in
                            let message =
                                (feedBackInfo["message"] as? String)?.trimmingCharacters(
                                    in: .whitespacesAndNewlines)
                                ?? errorSomethingWentWrong
                            let isSuccess =
                                feedBackInfo["error"] == nil
                                && feedBackInfo["status"] as? String == APIStatus.success.rawValue
                                && !message.isEmpty
                            let status =
                                isSuccess ? APIStatus.success.rawValue : APIStatus.failure.rawValue

                            guard isSuccess
                            else {
                                DispatchQueue.main.async {
                                    updateResponse()
                                    self.failureToast()
                                }
                                return
                            }

                            func updateResponse() {
                                AppRemarkService.shared.remarkResponse = [
                                    "status": status, "message": message,
                                ]
                            }

                            DispatchQueue.main.async {
                                self.showToast(message: message) { success in
                                    guard success else { return }
                                    DispatchQueue.global().asyncAfter(deadline: .now() + 1) {
                                        DispatchQueue.main.async {
                                            self.dismissController()
                                            self.hideLoader()
                                            updateResponse()
                                            return
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            } else if appsOnAirAppId.isEmpty {
                self.failureToast()
            } else {
                self.failureToast(isNetworkError: true)
            }
        }
    }

    //MARK: - UICollectionDelegate
    extension RemarkController: UICollectionViewDelegate, UICollectionViewDataSource,
        UICollectionViewDelegateFlowLayout
    {

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int)
            -> Int
        {
            let count = self.selectedImage?.count ?? 0
            return (count < 2 ? count + 1 : count)
        }

        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath)
            -> UICollectionViewCell
        {

            guard indexPath.row < (self.selectedImage?.count ?? 0) else {
                let cell =
                    collectionView.dequeueReusableCell(
                        withReuseIdentifier: "AddImageCVCell", for: indexPath) as? AddImageCVCell

                return cell ?? UICollectionViewCell()
            }
            let inx = indexPath.row

            let cell =
                collectionView.dequeueReusableCell(
                    withReuseIdentifier: "ImageViewCell", for: indexPath) as? ImageViewCell

            cell?.imageView.image = selectedImage?[inx]
            cell?.imageView.layer.masksToBounds = true
            cell?.imageView.contentMode = .scaleAspectFit
            cell?.imageView.clipsToBounds = true

            cell?.bgImageView.layer.masksToBounds = true
            cell?.bgImageView.clipsToBounds = true
            cell?.bgImageView.backgroundColor = sColorWhite
            cell?.bgImageView.addShadows(
                shadowColor: sColorGray.cgColor, shadowOffset: CGSize(width: 5, height: 3),
                shadowOpacity: 0.9, shadowRadius: 6, cornerRadiusIs: 6)

            cell?.btnRemove.tag = inx
            cell?.btnRemove.addTarget(
                self, action: #selector(removeSnapshot(_:)), for: .touchUpInside)

            return cell ?? UICollectionViewCell()
        }

        func collectionView(
            _ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
            sizeForItemAt indexPath: IndexPath
        ) -> CGSize {
            return CGSize(width: ((screenWidth) - 16) / 3, height: ((screenHeight)) * 0.25)
        }

        func collectionView(
            _ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath
        ) {
            if indexPath.row >= (self.selectedImage?.count ?? 0) {
                self.selectImagePopup()
            }
        }

    }
    //MARK: - UITextViewDelegate
    extension RemarkController: UITextViewDelegate {
        func textViewDidBeginEditing(_ textView: UITextView) {

            if txtDescription.text == (txtDescriptionHintText ?? descriptionHintText) {
                txtDescription.text = ""
                txtDescription.textColor = UIColor.init(hex: inputTextColor) ?? sColorTextBlack
            }
        }

        func textViewDidEndEditing(_ textView: UITextView) {

            if txtDescription.text.isEmpty {
                txtDescription.text = txtDescriptionHintText ?? descriptionHintText
                txtDescription.textColor = UIColor.init(hex: hintColor) ?? sColorTextLightGray
            }
        }

        func textView(
            _ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String
        ) -> Bool {
            let newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
            let numberOfChars = newText.count
            if numberOfChars <= txtDescriptionCharLimit {
                descriptionCharLimit.text = "\(numberOfChars)/\(txtDescriptionCharLimit)"
            }
            return numberOfChars <= txtDescriptionCharLimit
        }
    }

    extension RemarkController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true, completion: nil)
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            picker.dismiss(animated: true, completion: nil)
            guard let image = info[.originalImage] as? UIImage else {
                fatalError(
                    "Expected a dictionary containing an image, but was provided the following: \(info)"
                )
            }
            self.selectedImage?.append(image)
            self.clView.reloadData()
        }
    }
    // MARK: - Ticket type drop down
    extension RemarkController {

        /// Native drop down: a button that opens a menu of ticket types
        func setupTicketTypeDropDown() {
            var config = UIButton.Configuration.plain()
            config.baseForegroundColor = sColorTextBlack
            config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8)
            config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer {
                var attributes = $0
                attributes.font = UIFont.systemFont(ofSize: 14)
                return attributes
            }
            self.dropDown.configuration = config
            self.dropDown.contentHorizontalAlignment = .leading
            self.dropDown.backgroundColor = sColorWhite
            self.dropDown.addCornerRadius(raduis: raduis)
            self.dropDown.showsMenuAsPrimaryAction = true

            // arrow pinned to the trailing edge, like the previous drop down
            let arrow = UIImageView(
                image: UIImage(
                    systemName: "chevron.down",
                    withConfiguration: UIImage.SymbolConfiguration(
                        pointSize: arrowSize ?? CGFloat(12), weight: .semibold)))
            arrow.tintColor = arrowColor ?? .black
            arrow.isUserInteractionEnabled = false
            arrow.translatesAutoresizingMaskIntoConstraints = false
            self.dropDown.addSubview(arrow)
            NSLayoutConstraint.activate([
                arrow.trailingAnchor.constraint(equalTo: self.dropDown.trailingAnchor, constant: -12),
                arrow.centerYAnchor.constraint(equalTo: self.dropDown.centerYAnchor),
            ])
            self.dropDown.configuration?.contentInsets.trailing = 12 + (arrowSize ?? 12) + 8

            self.updateTicketTypeMenu()
        }

        func updateTicketTypeMenu() {
            guard let dropDown = self.dropDown else { return }
            dropDown.configuration?.title = self.ticketType[self.selectedTicketTypeIndex]
            dropDown.menu = UIMenu(
                children: self.ticketType.enumerated().map { index, title in
                    UIAction(title: title, state: index == self.selectedTicketTypeIndex ? .on : .off)
                    { [weak self] _ in
                        self?.view.endEditing(true)
                        self?.selectedTicketTypeIndex = index
                    }
                })
        }
    }
    // MARK: - Keyboard
    extension RemarkController {

        /// Done toolbar above the keyboard, and tapping outside the text view hides the keyboard
        func setupKeyboardDismissal() {
            let toolbar = UIToolbar(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: 44))
            toolbar.items = [
                UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
                UIBarButtonItem(
                    barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard)),
            ]
            toolbar.sizeToFit()
            self.txtDescription.inputAccessoryView = toolbar

            let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            tap.cancelsTouchesInView = false
            self.view.addGestureRecognizer(tap)
        }

        @objc func dismissKeyboard() {
            self.view.endEditing(true)
        }
    }
#endif
