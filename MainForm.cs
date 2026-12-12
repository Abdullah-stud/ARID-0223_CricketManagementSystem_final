using System;
using System.Drawing;
using System.Windows.Forms;

namespaceARID0223CricketManagementSystem
{
    public class MainForm : Form
    {
        private Panel content;
        private Label heading;
        private readonly System.Collections.Generic.List<ModuleDefinition> modules = ModuleDefinition.All();

        public MainForm()
        {
            Text = "ARID-0250 - Cricket Management System";
            StartPosition = FormStartPosition.CenterScreen;
            Width = 1050;
            Height = 650;
            MinimumSize = new Size(850, 550);
            BuildLayout();
            ShowHome();
        }

        private void BuildLayout()
        {
            // Plain Windows Forms controls: no custom colours or decorative styling.
            Panel top = new Panel { Dock = DockStyle.Top, Height = 65 };
            heading = new Label {
                Text = "Cricket Management System",
                Dock = DockStyle.Fill,
                TextAlign = ContentAlignment.MiddleCenter,
                Font = new Font("Microsoft Sans Serif", 16, FontStyle.Bold)
            };
            top.Controls.Add(heading);

            FlowLayoutPanel menu = new FlowLayoutPanel {
                Dock = DockStyle.Top,
                Height = 42,
                Padding = new Padding(8, 4, 8, 4),
                WrapContents = false,
                AutoScroll = true
            };
            AddMenuButton(menu, "Home", ShowHome);
            foreach (ModuleDefinition module in modules)
            {
                ModuleDefinition current = module;
                AddMenuButton(menu, current.Title, delegate { OpenModule(current); });
            }

            content = new Panel { Dock = DockStyle.Fill, Padding = new Padding(12) };
            Controls.Add(content);
            Controls.Add(menu);
            Controls.Add(top);
        }

        private void AddMenuButton(FlowLayoutPanel menu, string title, Action action)
        {
            Button button = new Button {
                Text = title,
                AutoSize = true,
                Height = 30,
                Margin = new Padding(3)
            };
            button.Click += delegate { action(); };
            menu.Controls.Add(button);
        }

        private void ShowHome()
        {
            heading.Text = "Cricket Management System";
            content.Controls.Clear();

            Label student = new Label {
                Text = "Student: Abdullah Nawaz     ARID No: 24-Arid-0228",
                AutoSize = true,
                Location = new Point(15, 20)
            };
           
            Label instruction = new Label {
                Text = "Select any module from the menu above.",
                AutoSize = true,
                Location = new Point(15, 95)
            };
            content.Controls.Add(student);
         
            content.Controls.Add(instruction);
        }

        private void OpenModule(ModuleDefinition module)
        {
            heading.Text = module.Title;
            content.Controls.Clear();
            ModuleControl control = new ModuleControl(module) { Dock = DockStyle.Fill };
            content.Controls.Add(control);
        }
    }
}
