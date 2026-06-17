
import CoreData

//public typealias ProductEntityCoreDataPropertiesSet = NSSet

extension ProductEntity {

//    @nonobjc public class func fetchRequest() -> NSFetchRequest<ProductEntity> {
//        return NSFetchRequest<ProductEntity>(entityName: "ProductEntity")
//    }

    @NSManaged public var price: Double
    @NSManaged public var title: String?
    @NSManaged public var quantity: Int32
    @NSManaged public var filename: String?

}

extension ProductEntity : Identifiable {}
