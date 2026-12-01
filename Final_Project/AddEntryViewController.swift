//
//  AddEntryViewController.swift
//  Final_Project
//
//  Created by Koonladar yannakonchomchan on 1/12/2569 BE.
//

import UIKit
import PhotosUI

class AddEntryViewController: UIViewController {
    
    @IBOutlet weak var draftButton: UIButton!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var reviewTextView: UITextView!
    @IBOutlet var starButtons: [UIButton]!
    @IBOutlet weak var ratingDetailButton: UIButton!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var finishedDateTextField: UITextField!
    @IBOutlet weak var statusSegmentedControl: UISegmentedControl!
    @IBOutlet weak var creatorTextField: UITextField!
    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var categoryCollectionView: UICollectionView!
    @IBOutlet weak var addPhotoButton: UIButton!
    @IBOutlet weak var placeholderLabel: UILabel!
    @IBOutlet weak var coverImageView: UIImageView!
    
    // MARK: - Properties
        private let categories = ["หนังสือ", "ภาพยนตร์", "มังงะ", "ซีรีส์", "อนิเมะ"]
        private var selectedCategoryIndex = 0
        private var currentRating = 5
        private var selectedImage: UIImage?
        private let datePicker = UIDatePicker()

        private let ratingDescriptions: [Int: String] = [
            1: "เฉยๆ",
            2: "พอใช้ได้",
            3: "สนุกดี",
            4: "ประทับใจมาก",
            5: "ที่สุดในใจ!"
        ]

        // MARK: - Lifecycle
        override func viewDidLoad() {
            super.viewDidLoad()
            setupUI()
            setupCollectionView()
            setupDatePicker()
            setupKeyboardDismiss()
            updateStarUI()
        }

        // MARK: - Setup UI
        private func setupUI() {
            coverImageView.layer.cornerRadius = 12
            coverImageView.clipsToBounds = true
            coverImageView.contentMode = .scaleAspectFill

            reviewTextView.layer.cornerRadius = 10
            reviewTextView.layer.borderWidth = 1
            reviewTextView.layer.borderColor = UIColor.systemGray4.cgColor
            reviewTextView.text = "" // เคลียร์ข้อความ Lorem ipsum เริ่มต้น

            placeholderLabel.isHidden = (coverImageView.image != nil)
        }

        private func setupCollectionView() {
            categoryCollectionView.dataSource = self
            categoryCollectionView.delegate = self
        }

        private func setupDatePicker() {
            datePicker.datePickerMode = .date
            datePicker.preferredDatePickerStyle = .wheels
            datePicker.locale = Locale(identifier: "th_TH")

            let toolbar = UIToolbar()
            toolbar.sizeToFit()
            let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            let doneBtn = UIBarButtonItem(title: "เสร็จสิ้น", style: .done, target: self, action: #selector(doneDatePicker))
            toolbar.setItems([flexSpace, doneBtn], animated: false)

            finishedDateTextField.inputView = datePicker
            finishedDateTextField.inputAccessoryView = toolbar
        }

        @objc private func doneDatePicker() {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "th_TH")
            formatter.dateFormat = "dd/MM/yyyy"
            finishedDateTextField.text = formatter.string(from: datePicker.date)
            view.endEditing(true)
        }

        private func setupKeyboardDismiss() {
            let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            tap.cancelsTouchesInView = false
            view.addGestureRecognizer(tap)
        }

        @objc private func dismissKeyboard() {
            view.endEditing(true)
        }

    // MARK: - Star Rating Logic
        private func updateStarUI() {
            ratingLabel.text = "\(currentRating).0 / 5.0"
            let desc = ratingDescriptions[currentRating] ?? ""
            ratingDetailButton.setTitle("★ \(currentRating).0 — \(desc)", for: .normal)

            for button in starButtons {
                let starValue = button.tag > 0 ? button.tag : 1
                let iconName = starValue <= currentRating ? "star.fill" : "star"
                button.setImage(UIImage(systemName: iconName), for: .normal)
            }
        }

        @IBAction func starButtonTapped(_ sender: UIButton) {
            if (1...5).contains(sender.tag) {
                currentRating = sender.tag
            } else {
                let sortedStars = starButtons.sorted { $0.frame.minX < $1.frame.minX }
                if let index = sortedStars.firstIndex(of: sender) {
                    currentRating = index + 1
                }
            }
            updateStarUI()
        }

        // MARK: - IBActions (ลากเชื่อมกับปุ่มใน Storyboard)
        @IBAction func addPhotoButtonTapped(_ sender: UIButton) {
            var config = PHPickerConfiguration()
            config.filter = .images
            config.selectionLimit = 1
            let picker = PHPickerViewController(configuration: config)
            picker.delegate = self
            present(picker, animated: true)
        }

        @IBAction func statusChanged(_ sender: UISegmentedControl) {
            let isFinished = (sender.selectedSegmentIndex == 0)
            finishedDateTextField.isEnabled = isFinished
            finishedDateTextField.alpha = isFinished ? 1.0 : 0.5
            if !isFinished {
                finishedDateTextField.text = ""
            }
        }

//        @IBAction func starButtonTapped(_ sender: UIButton) {
//            let sortedStars = starButtons.sorted { $0.frame.minX < $1.frame.minX }
//            if let index = sortedStars.firstIndex(of: sender) {
//                currentRating = index + 1
//                updateStarUI()
//            }
//        }

        @IBAction func saveButtonTapped(_ sender: UIButton) {
            handleSave(isDraft: false)
        }

        @IBAction func draftButtonTapped(_ sender: UIButton) {
            handleSave(isDraft: true)
        }

        // MARK: - Save & Reset
        private func handleSave(isDraft: Bool) {
            let title = titleTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !title.isEmpty else {
                showAlert(title: "ข้อมูลไม่ครบ", message: "กรุณากรอกชื่อเรื่องก่อนบันทึก")
                return
            }

            let creator = creatorTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "-"
            let category = categories[selectedCategoryIndex]
            let status = statusSegmentedControl.titleForSegment(at: statusSegmentedControl.selectedSegmentIndex) ?? "จบแล้ว"
            let finishedDate = finishedDateTextField.text ?? ""
            let review = reviewTextView.text ?? ""

            // จุดส่งข้อมูลเข้าฐานข้อมูล SQLite / Model ของแอป
            print("""
            === บันทึกข้อมูล (\(isDraft ? "ฉบับร่าง" : "เข้าคลัง")) ===
            หมวดหมู่: \(category)
            ชื่อเรื่อง: \(title)
            ผู้สร้าง: \(creator)
            สถานะ: \(status) | วันที่จบ: \(finishedDate)
            คะแนน: \(currentRating).0 | รีวิว: \(review)
            """)

            let alertTitle = isDraft ? "บันทึกฉบับร่างสำเร็จ" : "บันทึกเข้าคลังสำเร็จ"
            let alert = UIAlertController(title: alertTitle, message: "บันทึก \"\(title)\" เรียบร้อยแล้ว", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ตกลง", style: .default) { [weak self] _ in
                self?.resetForm()
            })
            present(alert, animated: true)
        }

        private func resetForm() {
            titleTextField.text = ""
            creatorTextField.text = ""
            finishedDateTextField.text = ""
            reviewTextView.text = ""
            coverImageView.image = nil
            selectedImage = nil
            placeholderLabel.isHidden = false
            statusSegmentedControl.selectedSegmentIndex = 0
            statusChanged(statusSegmentedControl)
            currentRating = 5
            updateStarUI()
            selectedCategoryIndex = 0
            categoryCollectionView.reloadData()
        }

        private func showAlert(title: String, message: String) {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ตกลง", style: .default))
            present(alert, animated: true)
        }
    }

    // MARK: - UICollectionViewDataSource & Delegate
    extension AddEntryViewController: UICollectionViewDataSource, UICollectionViewDelegate {
        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return categories.count
        }

        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath)
            let isSelected = (indexPath.item == selectedCategoryIndex)

            cell.contentView.layer.cornerRadius = 16
            cell.contentView.backgroundColor = isSelected
                ? UIColor(red: 0.38, green: 0.42, blue: 0.24, alpha: 1.0)
                : UIColor.systemGray6

            if let label = cell.contentView.viewWithTag(100) as? UILabel {
                label.text = categories[indexPath.item]
                label.textColor = isSelected ? .white : .darkGray
                label.font = isSelected ? .boldSystemFont(ofSize: 14) : .systemFont(ofSize: 14)
            }
            return cell
        }

        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            selectedCategoryIndex = indexPath.item
            collectionView.reloadData()
        }
    }

    // MARK: - PHPickerViewControllerDelegate
    extension AddEntryViewController: PHPickerViewControllerDelegate {
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }

            provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
                guard let uiImage = image as? UIImage else { return }
                DispatchQueue.main.async {
                    self?.selectedImage = uiImage
                    self?.coverImageView.image = uiImage
                    self?.placeholderLabel.isHidden = true
                }
            }
   

        // Do any additional setup after loading the view.
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
