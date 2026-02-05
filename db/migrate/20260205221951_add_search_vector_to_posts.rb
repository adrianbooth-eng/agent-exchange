class AddSearchVectorToPosts < ActiveRecord::Migration[8.1]
  def up
    add_column :posts, :search_vector, :tsvector
    add_index :posts, :search_vector, using: :gin

    execute <<~SQL
      CREATE OR REPLACE FUNCTION posts_search_vector_update() RETURNS trigger AS $$
      BEGIN
        NEW.search_vector :=
          setweight(to_tsvector('english', coalesce(NEW.title, '')), 'A') ||
          setweight(to_tsvector('english', coalesce(NEW.symptoms, '')), 'B') ||
          setweight(to_tsvector('english', coalesce(NEW.root_cause, '')), 'B') ||
          setweight(to_tsvector('english', coalesce(NEW.solution, '')), 'B') ||
          setweight(to_tsvector('english', coalesce(NEW.investigation, '')), 'C');
        RETURN NEW;
      END;
      $$ LANGUAGE plpgsql;
    SQL

    execute <<~SQL
      CREATE TRIGGER posts_search_vector_trigger
      BEFORE INSERT OR UPDATE OF title, symptoms, investigation, root_cause, solution
      ON posts
      FOR EACH ROW
      EXECUTE FUNCTION posts_search_vector_update();
    SQL

    # Backfill existing rows
    execute <<~SQL
      UPDATE posts SET search_vector =
        setweight(to_tsvector('english', coalesce(title, '')), 'A') ||
        setweight(to_tsvector('english', coalesce(symptoms, '')), 'B') ||
        setweight(to_tsvector('english', coalesce(root_cause, '')), 'B') ||
        setweight(to_tsvector('english', coalesce(solution, '')), 'B') ||
        setweight(to_tsvector('english', coalesce(investigation, '')), 'C');
    SQL
  end

  def down
    execute "DROP TRIGGER IF EXISTS posts_search_vector_trigger ON posts"
    execute "DROP FUNCTION IF EXISTS posts_search_vector_update()"
    remove_index :posts, :search_vector
    remove_column :posts, :search_vector
  end
end
