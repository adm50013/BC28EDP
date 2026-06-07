
page 33066135 "Material Management RC"
{
    ApplicationArea = All;
    Caption = 'Material & Asset Management';
    PageType = RoleCenter;

    layout
    {
        area(rolecenter)
        {
            // 🔥 Headline
            part(Headline; "Asset Headline")
            {
                ApplicationArea = All;
            }

            // 🔥 Dashboard (Cue)
            part(Dashboard; "Asset Dashboard")
            {
                ApplicationArea = All;
            }
            part(DeptChart; "Department Asset Dashboard")
            {
                ApplicationArea = All;
            }
            // 🔥 Chart
            // part(Chart; "Department Asset Chart")
            // {
            //     ApplicationArea = All;
            // }
        }
    }

    actions
    {
        area(Sections)
        {
            // ========================
            // 📦 MASTER DATA
            // ========================
            group("Masters")
            {
                Caption = 'Masters';

                action(Items)
                {
                    Caption = 'Items';
                    RunObject = Page "Item List";
                }

                action(Vendors)
                {
                    Caption = 'Vendors';
                    RunObject = Page "Vendor List";
                }

                action("Buildings")
                {
                    Caption = 'Buildings';
                    RunObject = Page "Building Master List";
                }

                action("Space Types")
                {
                    Caption = 'Space Types';
                    RunObject = Page "Space Type List";
                }
            }

            // ========================
            // 🔄 TRANSACTIONS
            // ========================
            group("Transactions")
            {
                Caption = 'Transactions';

                action("Material Indent")
                {
                    RunObject = Page "Material Indent List";
                }

                action("Material Issue")
                {
                    RunObject = Page "Material Issue List";
                }

                action("Purchase Indent")
                {
                    RunObject = Page "Purchase Indent List";
                }

                action("Purchase Orders")
                {
                    RunObject = Page "Purchase Order List";
                }
            }

            // ========================
            // 🏢 ASSET MANAGEMENT
            // ========================
            group("Asset Management")
            {
                Caption = 'Asset Management';

                action("Asset Assignment")
                {
                    RunObject = Page "Asset Assignment List";
                }

                action("Asset Deployment")
                {
                    RunObject = Page "Asset Deployment List";
                }

                action("Asset Movement")
                {
                    Caption = 'Asset Movement Ledger';
                    RunObject = Page "Asset Movement Ledger";
                }

                action("Consumables")
                {
                    Caption = 'Consumable Ledger';
                    RunObject = Page "Consumable Issue Ledger List";
                }

                action("My Approvals")
                {
                    RunObject = Page "My Asset Approvals";
                }
            }

            // ========================
            // 📈 REPORTS
            // ========================
            group("Reports & Analysis")
            {
                Caption = 'Reports & Analysis';

                action("Department Summary")
                {
                    RunObject = Page "Department Asset Summary";
                }
            }

            // ========================
            // ⚙ SETUP
            // ========================
            group("Setup")
            {
                Caption = 'Setup';

                action("Material Setup")
                {
                    RunObject = Page "Material Setup";
                }
                action("FA Setup")
                {
                    RunObject = page "Fixed Asset Setup";
                }
            }
        }
    }
}