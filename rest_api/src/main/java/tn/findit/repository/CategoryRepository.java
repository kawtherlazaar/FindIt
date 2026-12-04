package tn.findit.repository;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import tn.findit.model.Category;

public interface CategoryRepository extends JpaRepository<Category, Long> {
    Optional<Category> findByName(String name);
}
