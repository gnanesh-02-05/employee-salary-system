class CreateEmployees < ActiveRecord::Migration[8.1]
  def change
    create_table :employees do |t|
      t.string :first_name
      t.string :last_name
      t.string :email
      t.string :job_title
      t.string :department
      t.string :country
      t.decimal :salary, precision: 12, scale: 2
      t.date :hire_date

      t.timestamps
    end
    add_index :employees, :email, unique: true
    add_index :employees, :country
    add_index :employees, :job_title
    add_index :employees, :department
  end
end
