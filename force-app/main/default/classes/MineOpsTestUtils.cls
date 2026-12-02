/**
 * Utilidades compartidas para tests. Crea un usuario interno con el permission
 * set MineOps_Internal_User, porque el admin no tiene FLS sobre los campos custom.
 */
@IsTest
public class MineOpsTestUtils {
  public static User createInternalUser(String alias) {
    User u = createUserWithoutPermissionSet(alias);
    PermissionSet ps = [
      SELECT Id
      FROM PermissionSet
      WHERE Name = 'MineOps_Internal_User'
      LIMIT 1
    ];
    insert new PermissionSetAssignment(
      AssigneeId = u.Id,
      PermissionSetId = ps.Id
    );
    return u;
  }

  public static User createUserWithoutPermissionSet(String alias) {
    Profile standard = [
      SELECT Id
      FROM Profile
      WHERE Name = 'Standard User'
      LIMIT 1
    ];
    String uname =
      alias +
      '.' +
      Datetime.now().getTime() +
      '@mineops360.test';
    User u = new User(
      Alias = alias,
      Email = uname,
      Username = uname,
      LastName = 'Tester',
      ProfileId = standard.Id,
      TimeZoneSidKey = 'America/Lima',
      LocaleSidKey = 'es_PE',
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'es'
    );
    insert u;
    return u;
  }
}
