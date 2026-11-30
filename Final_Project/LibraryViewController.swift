import UIKit

class LibraryViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var categoryCollectionView: UICollectionView!
    @IBOutlet weak var mediaCollectionView: UICollectionView!
    
    private var selectedItem: MediaItem?
    private var mediaItems: [MediaItem] = []
    
    var categories: [String] = ["ทั้งหมด", "หนังสือ", "ภาพยนตร์", "อนิเมะ"]
    var selectedCategoryIndex: Int = 0
    
    let activeBgColor = UIColor(red: 58/255, green: 79/255, blue: 26/255, alpha: 1.0) // #3A4F1A
    let inactiveBgColor = UIColor(red: 235/255, green: 234/255, blue: 222/255, alpha: 1.0) // #EBEADE
    let inactiveTextColor = UIColor(red: 74/255, green: 74/255, blue: 64/255, alpha: 1.0)
    
    @IBOutlet weak var sortButton: UIButton!

    func setupSortMenu() {
        let latestAction = UIAction(title: "บันทึกล่าสุด", state: .on) { [weak self] _ in
            self?.sortButton.setTitle("บันทึกล่าสุด", for: .normal)
            self?.sortMedia(ascending: false)
        }

        let oldestAction = UIAction(title: "บันทึกเก่าสุด", state: .off) { [weak self] _ in
            self?.sortButton.setTitle("บันทึกเก่าสุด", for: .normal)
            self?.sortMedia(ascending: true)
        }

        let menu = UIMenu(options: .singleSelection, children: [latestAction, oldestAction])
        sortButton.menu = menu
        sortButton.showsMenuAsPrimaryAction = true
    }

    func sortMedia(ascending: Bool) {
        print(ascending ? "เก่าสุดไปล่าสุด" : "ล่าสุดไปเก่าสุด")
        // TODO: ใส่โค้ดเรียงลำดับข้อมูลรายการสื่อ แล้ว reloadData()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
                
        loadMediaFromDatabase()
        
        categoryCollectionView.backgroundColor = .clear
        
        categoryCollectionView.dataSource = self
        categoryCollectionView.delegate = self
        
        mediaCollectionView.dataSource = self
        mediaCollectionView.delegate = self
        
        categoryCollectionView.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        if let flowLayout = mediaCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.estimatedItemSize = .zero
        }
        
        if let layout = categoryCollectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
            layout.minimumInteritemSpacing = 8
        }
        searchBar.delegate = self
        setupSortMenu()
    }
    
    //ทดลอง
    private func loadMediaFromDatabase() {
        mediaItems = [
                MediaItem(
                    id: 1,
                    title: "ตัวอย่างหนังสือ 1",
                    creator: "ผู้แต่ง A",
                    dateText: "จบเมื่อ 23 ม.ค. 2024",
                    category: "หนังสือ",
                    rating: 5.0,
                    statusText: "อ่านจบแล้ว",
                    coverImageName: nil,
                    isFavorite: true
                )
            ]
            mediaCollectionView.reloadData()
    }
    

    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == categoryCollectionView {
            return categories.count + 1
        } else {
            return mediaItems.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == categoryCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath)
            
            guard let titleLabel = cell.viewWithTag(100) as? UILabel else { return cell }
            
            cell.layer.cornerRadius = 18
            cell.layer.masksToBounds = true
            
            if indexPath.item == categories.count {
                titleLabel.text = "+ เพิ่มหมวด"
                cell.backgroundColor = inactiveBgColor
                titleLabel.textColor = inactiveTextColor
                
                cell.layer.borderWidth = 1
                cell.layer.borderColor = inactiveTextColor.withAlphaComponent(0.3).cgColor
            } else {
                cell.layer.borderWidth = 0
                let categoryName = categories[indexPath.item]
                
                let countText = getCountForCategory(categoryName)
                titleLabel.text = "\(categoryName) \(countText)"
                
                if indexPath.item == selectedCategoryIndex {
                    cell.backgroundColor = activeBgColor
                    titleLabel.textColor = .white
                    titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
                } else {
                    cell.backgroundColor = inactiveBgColor
                    titleLabel.textColor = inactiveTextColor
                    titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
                }
            }
            return cell
        }
        else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MediaCardCell", for: indexPath) as! FavoriteCollectionViewCell
            return cell
        }
    }
        

    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == categoryCollectionView {
            if indexPath.item == categories.count {
                showAddCategoryAlert()
                return
            }
            
            selectedCategoryIndex = indexPath.item
            
            collectionView.reloadData()
            collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
            
            let selectedCategory = categories[selectedCategoryIndex]
            filterMedia(by: selectedCategory)
        } else if collectionView == mediaCollectionView {
            selectedItem = mediaItems[indexPath.item]
            performSegue(withIdentifier: "showDetail", sender: self)
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showDetail",
           let detailVC = segue.destination as? BookDetailViewController {
            detailVC.item = selectedItem
        }
    }
    


    func showAddCategoryAlert() {
        let alert = UIAlertController(title: "เพิ่มหมวดหมู่ใหม่", message: "พิมพ์ชื่อหมวดหมู่สื่อที่ต้องการเก็บ", preferredStyle: .alert)
            
        alert.addTextField { textField in
            textField.placeholder = "เช่น ซีรีส์, มังงะ, พอดแคสต์"
        }
            
        let cancelAction = UIAlertAction(title: "ยกเลิก", style: .cancel, handler: nil)
        let addAction = UIAlertAction(title: "เพิ่ม", style: .default) { [weak self] _ in
            guard let self = self,
                  let textField = alert.textFields?.first,
                  let newCategory = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !newCategory.isEmpty else { return }
                
            if !self.categories.contains(newCategory) {
                self.categories.append(newCategory)

                self.selectedCategoryIndex = self.categories.count - 1
                self.categoryCollectionView.reloadData()
                    
                let newIndexPath = IndexPath(item: self.selectedCategoryIndex, section: 0)
                self.categoryCollectionView.scrollToItem(at: newIndexPath, at: .centeredHorizontally, animated: true)
                    
                self.filterMedia(by: newCategory)
            }
        }
            
        alert.addAction(cancelAction)
        alert.addAction(addAction)
            
        present(alert, animated: true)
    }



    func getCountForCategory(_ category: String) -> String {
        switch category {
        case "ทั้งหมด": return "(42)"
        case "หนังสือ": return "(12)"
        case "ภาพยนตร์": return "(15)"
        case "อนิเมะ": return "(15)"
        default: return "(00)"
        }
    }

    func filterMedia(by category: String) {
        print("กำลังแสดงข้อมูลหมวดหมู่: \(category)")
    }
}



extension LibraryViewController: UISearchBarDelegate {
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.resignFirstResponder()
    }
}

extension LibraryViewController {
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let spacing: CGFloat = 12
        let horizontalInset: CGFloat = 16
        let totalHorizontalSpace = (horizontalInset * 2) + spacing
        let width = (collectionView.bounds.width - totalHorizontalSpace) / 2
        let height: CGFloat = 310
        return CGSize(width: width, height: height)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
}
