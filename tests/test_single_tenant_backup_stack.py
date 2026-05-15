from pathlib import Path

REPO = Path(__file__).resolve().parents[1]


def read(rel_path: str) -> str:
    return (REPO / rel_path).read_text()


def test_backup_env_uses_local_password_file_and_not_bitwarden():
    text = read("config/backup.env.example")
    assert 'RESTIC_PASSWORD_FILE=' in text
    assert 'BITWARDEN' not in text
    assert 'BACKUP_CUSTOMER_CODE' not in text


def test_runtime_scripts_use_restic_password_file_and_no_bitwarden_library():
    for rel_path in [
        'scripts/run_backup.sh',
        'scripts/run_maintenance.sh',
        'scripts/09_validate_setup.sh',
    ]:
        text = read(rel_path)
        assert 'RESTIC_PASSWORD_FILE' in text
        assert 'lib_bitwarden' not in text
        assert 'bw_' not in text


def test_install_and_systemd_paths_are_linux_style_not_openclaw_specific():
    for rel_path in [
        'install.sh',
        'systemd/backup-stack-backup.service',
        'systemd/backup-stack-maintenance.service',
    ]:
        text = read(rel_path)
        assert '/opt/backup-stack' in text
        assert '/root/.openclaw/workspace' not in text


def test_dependency_scripts_no_longer_require_bitwarden_cli():
    for rel_path in ['scripts/check_prereqs.sh', 'scripts/install_prereqs.sh']:
        text = read(rel_path)
        assert ' bw' not in text
        assert 'bitwarden' not in text.lower()


def test_collective_sqlite_database_seeded_in_example_inventory():
    text = read('config/sqlite_sources.txt.example')
    assert '/var/lib/collective-crm/collective.sqlite' in text


def test_docs_no_longer_reference_bitwarden_or_openclaw_paths():
    for rel_path in ['README.md', 'docs/RESTORE_GUIDE.md']:
        text = read(rel_path)
        assert 'Bitwarden' not in text
        assert '/root/.openclaw/workspace' not in text
