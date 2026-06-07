
page 33066375 "Edupack RoleCenter"
{
    ApplicationArea = All;
    Caption = 'HR & Payroll Role Center';
    PageType = RoleCenter;

    layout
    {
        area(rolecenter)
        {
            part(Headline; "Headline RC Order Processor")
            {
                ApplicationArea = Basic, Suite;
            }

            // 🔹 Add useful cues (future)
            // part(Cues; "HR Payroll Cue")
        }
    }

    actions
    {
        area(Sections)
        {
            // 🔥 1. SETUP
            group("Setup")
            {
                Caption = 'Setup';

                action("Payroll Setup")
                {
                    Caption = 'Payroll Setup';
                    Image = Setup;
                    RunObject = Page "HRPayroll Setup";
                }

                action("Payroll Year")
                {
                    Caption = 'Payroll Year';
                    Image = Calendar;
                    RunObject = Page "Payroll Year List";
                }

                action("Salary Cycle")
                {
                    Caption = 'Salary Cycle';
                    Image = Period;
                    RunObject = Page "Payroll Salary Cycle";
                }

                action("Shift Master")
                {
                    Caption = 'Shift Master';
                    Image = Setup;
                    RunObject = Page "Shift Master List";
                }

                action("HR Group")
                {
                    Caption = 'HR Group';
                    RunObject = Page "HR Group";
                }
            }

            // 🔥 2. MASTERS
            group("Masters")
            {
                Caption = 'Masters';

                action("Salary Component")
                {
                    Caption = 'Salary Component';
                    Image = Components;
                    RunObject = Page "Salary Component List";
                }

                action("Salary Structure")
                {
                    Caption = 'Salary Structure';
                    Image = Components;
                    RunObject = Page "Salary Structure List";
                }

                action("Employee Pay Structure")
                {
                    Caption = 'Employee Pay Structure';
                    Image = Employee;
                    RunObject = Page "Employee Pay Structure List";
                }
                action("Holiday")
                {
                    Caption = 'Holiday';
                    RunObject = Page "Holiday Master List";
                }

                action("Weekly Off")
                {
                    Caption = 'Weekly Off';
                    RunObject = Page "Weekly Off List";
                }
            }

            // 🔥 3. LEAVE MANAGEMENT
            group("Leave Management")
            {
                Caption = 'Leave Management';

                action("Leave Component")
                {
                    Caption = 'Leave Component';
                    RunObject = Page "Leave Component List";
                }

                action("Leave Type")
                {
                    Caption = 'Leave Type';
                    RunObject = Page "Leave Type List";
                }

                action("Leave Group")
                {
                    Caption = 'Leave Group';
                    RunObject = Page "Leave Group";
                }

                action("Leave Allocation")
                {
                    Caption = 'Leave Allocation';
                    RunObject = Page "Leave Allocation";
                }

                action("Leave Application")
                {
                    Caption = 'Leave Application';
                    RunObject = Page "Leave Application List";
                }

                action("Leave Ledger")
                {
                    Caption = 'Leave Ledger Entries';
                    RunObject = Page "Leave Ledger Entries";
                }
            }

            // 🔥 4. ATTENDANCE
            group("Attendance")
            {
                Caption = 'Attendance';

                action("Employee Punch")
                {
                    Caption = 'Employee Punch';
                    Image = Timesheet;
                    RunObject = Page "Employee Punch";
                }

                action("Attendance List")
                {
                    Caption = 'Employee Attendance';
                    Image = List;
                    RunObject = Page "Employee Attendance List";
                }

                action("Monthly Attendance Process")
                {
                    Caption = 'Monthly Process';
                    Image = Process;
                    RunObject = Page "Monthly Attendance Process";
                }
            }

            // 🔥 5. PAYROLL PROCESSING
            group("Payroll Processing")
            {
                Caption = 'Payroll Processing';
                action("Variable Pay Entry")
                {
                    Caption = 'Variable Pay Entry';
                    Image = Employee;
                    RunObject = Page "Payroll Variable Entry List";
                }

                action("Payroll")
                {
                    Caption = 'Payroll';
                    Image = Calculate;
                    RunObject = Page "Payroll List";
                }

                action("Payroll Line Details")
                {
                    Caption = 'Salary Register';
                    RunObject = Page "Payroll Line Details";
                }
                action("Payroll Register")
                {
                    Caption = 'Payroll Posting Register';
                    RunObject = Page "Payroll Posting Register List";
                }
            }
            group("Payment")
            {
                action("Salary Payment")
                {
                    Caption = 'Salary Payment';
                    RunObject = page "Salary Payment List";
                }
                action("History")
                {
                    Caption = 'Statutory Payment';
                    RunObject = page "Statutory Payment List";
                }
                action("StatutoryPaymentDetails")
                {
                    RunObject = page "Statutory Payment Details";
                }
            }
        }
    }
}