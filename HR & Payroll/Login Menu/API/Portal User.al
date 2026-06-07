page 33066412 "Portal Users API"
{
    PageType = API;
    APIPublisher = 'edupack';
    APIGroup = 'menu';
    APIVersion = 'v2.0';
    EntityName = 'portalUserWrite';
    EntitySetName = 'portalUsersWrite';
    SourceTable = "Portal Users";

    DelayedInsert = true;
    ModifyAllowed = true;   // Gateway updates hash, failed attempts, last login
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            field(loginId; rec."Login ID") { }
            field(Guid; Rec.Guid) { }
            field("BlockUser"; Rec."Block User") { }
            field("portalType"; Rec."Portal Type") { }
            field("userGroup"; Rec."User Group") { }
            field(password; rec.Password) { }           // legacy plaintext (only if you still store it)
            field(passwordHash; rec."Password Hash") { Editable = true; }
            field(tokenVersion; rec."Token Version") { }
            field(Department; Rec.Department) { }
            field("EmpName"; Rec."Emp Name") { }

        }
    }


}
