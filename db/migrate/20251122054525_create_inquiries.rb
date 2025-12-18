class CreateInquiries < ActiveRecord::Migration[8.1]
  def change
    create_table :inquiries do |t|
      t.string :email
      t.text :content

      t.timestamps
    end
  end
end
