package tn.findit.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import tn.findit.model.Item;

public interface ItemRepository extends JpaRepository<Item, Long> {

    @Query("SELECT i FROM Item i WHERE " +
           "(:type IS NULL OR :type = '' OR LOWER(i.type) = LOWER(:type)) AND " +
           "(:categoryId IS NULL OR :categoryId <= 0 OR i.category.id = :categoryId) AND " +
           "(:area IS NULL OR :area = '' OR LOWER(i.area) LIKE LOWER(CONCAT('%', :area, '%'))) AND " +
           "(:keyword IS NULL OR :keyword = '' OR LOWER(i.title) LIKE LOWER(CONCAT('%', :keyword, '%')) OR LOWER(i.description) LIKE LOWER(CONCAT('%', :keyword, '%')) OR LOWER(i.area) LIKE LOWER(CONCAT('%', :keyword, '%'))) " +
           "ORDER BY i.id DESC")
    List<Item> searchItems(
        @Param("keyword") String keyword,
        @Param("type") String type,
        @Param("categoryId") Long categoryId,
        @Param("area") String area
    );
}
