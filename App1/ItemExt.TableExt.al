tableextension 50100 "PTE_A Item Ext. App1" extends Item
{
    fields
    {
        field(50100; "PTE_A External Item No."; Text[30])
        {
            Caption = 'External Item No.';
            DataClassification = CustomerContent;
        }
        field(50101; "PTE_A External Item No. 2"; Text[30])
        {
            Caption = 'External Item No. 2';
            DataClassification = CustomerContent;
        }
    }
}
