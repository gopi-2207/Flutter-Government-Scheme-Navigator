import 'firestore_admin_list_page.dart';

class ManageDocumentsPage extends FirestoreAdminListPage {
  const ManageDocumentsPage({super.key}) : super(title: 'Manage Documents', collection: 'documents', primaryField: 'name', hint: 'Document name');
}
