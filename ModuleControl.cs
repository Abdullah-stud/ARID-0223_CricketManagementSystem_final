using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Linq;
using System.Windows.Forms;

namespaceARID0223CricketManagementSystem
{
    public class ModuleControl : UserControl
    {
        private readonly ModuleDefinition module;
        private readonly Dictionary<string, TextBox> fields = new Dictionary<string, TextBox>();
        private DataGridView grid;
        private TextBox searchBox;
        private string selectedKey;

        public ModuleControl(ModuleDefinition definition)
        {
            module = definition;
            BuildControls();
            LoadRecords();
        }

        private void BuildControls()
        {
            Panel formPanel = new Panel { Dock = DockStyle.Top, Height = 185, Padding = new Padding(5) };

            FlowLayoutPanel inputs = new FlowLayoutPanel {
                Dock = DockStyle.Top,
                Height = 105,
                AutoScroll = true,
                WrapContents = true
            };

            foreach (string column in module.Columns)
            {
                Panel item = new Panel { Width = 190, Height = 48, Margin = new Padding(3) };
                Label label = new Label {
                    Text = column,
                    AutoSize = true,
                    Location = new Point(2, 0)
                };
                TextBox box = new TextBox {
                    Name = column,
                    Width = 175,
                    Location = new Point(2, 20)
                };
                fields[column] = box;
                item.Controls.Add(label);
                item.Controls.Add(box);
                inputs.Controls.Add(item);
            }

            FlowLayoutPanel buttons = new FlowLayoutPanel {
                Dock = DockStyle.Bottom,
                Height = 38,
                WrapContents = false
            };
            AddButton(buttons, "Insert", InsertRecord);
            AddButton(buttons, "Update", UpdateRecord);
            AddButton(buttons, "Delete", DeleteRecord);
            AddButton(buttons, "Clear", ClearFields);
            AddButton(buttons, "View All", LoadRecords);

            searchBox = new TextBox { Width = 160, Margin = new Padding(8, 5, 3, 3) };
            buttons.Controls.Add(searchBox);
            AddButton(buttons, "Search", SearchRecords);

            formPanel.Controls.Add(inputs);
            formPanel.Controls.Add(buttons);

            grid = new DataGridView {
                Dock = DockStyle.Fill,
                ReadOnly = true,
                AllowUserToAddRows = false,
                MultiSelect = false,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill
            };
            grid.CellClick += GridCellClick;

            Controls.Add(grid);
            Controls.Add(formPanel);
        }

        private void AddButton(FlowLayoutPanel panel, string caption, Action action)
        {
            Button button = new Button {
                Text = caption,
                AutoSize = true,
                Height = 28,
                Margin = new Padding(3, 4, 3, 3)
            };
            button.Click += delegate { action(); };
            panel.Controls.Add(button);
        }

        private SqlParameter[] InputParameters(bool includeKeys)
        {
            return module.Columns
                .Where(c => includeKeys || !module.Keys.Contains(c))
                .Select(c => new SqlParameter("@" + c, fields[c].Text.Trim()))
                .ToArray();
        }

        private void CheckInputs()
        {
            foreach (string column in module.Columns)
            {
                if (String.IsNullOrWhiteSpace(fields[column].Text))
                    throw new Exception("Enter " + column + ".");
            }
        }

        private void InsertRecord()
        {
            try
            {
                CheckInputs();
                Db.Insert(module.Procedure, InputParameters(true));
                MessageBox.Show("Record inserted.");
                ClearFields();
                LoadRecords();
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Insert Error"); }
        }

        private string WhereKeys()
        {
            return String.Join(" AND ", module.Keys.Select(k => k + "=@key_" + k));
        }

        private SqlParameter[] KeyParameters()
        {
            return module.Keys.Select(k => new SqlParameter("@key_" + k, fields[k].Text.Trim())).ToArray();
        }

        private void UpdateRecord()
        {
            try
            {
                if (String.IsNullOrEmpty(selectedKey))
                    throw new Exception("Select a record from the table first.");
                CheckInputs();

                string setClause = String.Join(",",
                    module.Columns.Where(c => !module.Keys.Contains(c)).Select(c => c + "=@" + c));
                if (setClause.Length == 0) throw new Exception("There are no fields to update.");

                List<SqlParameter> parameters = InputParameters(false).ToList();
                parameters.AddRange(KeyParameters());
                Db.Execute("UPDATE " + module.Table + " SET " + setClause + " WHERE " + WhereKeys(), parameters.ToArray());

                MessageBox.Show("Record updated.");
                ClearFields();
                LoadRecords();
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Update Error"); }
        }

        private void DeleteRecord()
        {
            try
            {
                if (String.IsNullOrEmpty(selectedKey))
                    throw new Exception("Select a record from the table first.");

                if (MessageBox.Show("Delete selected record?", "Confirm",
                    MessageBoxButtons.YesNo) != DialogResult.Yes) return;

                Db.Execute("DELETE FROM " + module.Table + " WHERE " + WhereKeys(), KeyParameters());
                MessageBox.Show("Record deleted.");
                ClearFields();
                LoadRecords();
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Delete Error"); }
        }

        private void LoadRecords()
        {
            try
            {
                grid.DataSource = Db.GetTable("SELECT * FROM " + module.Table);
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Database Error"); }
        }

        private void SearchRecords()
        {
            try
            {
                string value = searchBox.Text.Trim();
                if (value == "") { LoadRecords(); return; }

                string conditions = String.Join(" OR ",
                    module.Columns.Select(c => "CAST(" + c + " AS NVARCHAR(255)) LIKE @value"));

                grid.DataSource = Db.GetTable(
                    "SELECT * FROM " + module.Table + " WHERE " + conditions,
                    new SqlParameter("@value", "%" + value + "%"));
            }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Search Error"); }
        }

        private void GridCellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0) return;

            DataGridViewRow row = grid.Rows[e.RowIndex];
            foreach (string column in module.Columns)
            {
                object value = row.Cells[column].Value;
                fields[column].Text = value == null || value == DBNull.Value
                    ? "" : Convert.ToString(value);
            }

            selectedKey = String.Join("|", module.Keys.Select(k => fields[k].Text));
        }

        private void ClearFields()
        {
            selectedKey = null;
            foreach (TextBox box in fields.Values) box.Clear();
        }
    }
}
