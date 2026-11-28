# CookieRunKingdomData

Дамп данных **CookieRun: Kingdom 7.11.102** для Android: игровые таблицы,
локализация, структуры protobuf, метаданные IL2CPP и материалы для анализа кода.

## Скачать

Клонировать последнюю версию репозитория:

```bash
git clone --depth 1 https://github.com/volkolucky/CookieRunKingdomData.git
cd CookieRunKingdomData
```

Или скачать [ZIP-архив](https://github.com/volkolucky/CookieRunKingdomData/archive/refs/heads/main.zip)
через **Code → Download ZIP** и распаковать его.

**Git LFS не требуется.** Крупные файлы хранятся в обычном Git как архивы `.xz`.

## Распаковать большие файлы

Из корня скачанного репозитория запустить:

```bash
python3 restore-large-files.py
```

В Windows, если Python доступен через `py`:

```powershell
py -3 restore-large-files.py
```

Скрипт восстановит 13 крупных файлов рядом с архивами. Например,
`IL2CPP/script.json.xz` будет распакован в `IL2CPP/script.json`.

При восстановлении проверяются размер и **SHA-256**. Архивы сохраняются;
существующий файл с другим содержимым не перезаписывается. Восстановленные
оригиналы добавлены в `.gitignore`.

Нужен Python с модулем `lzma`; устанавливать пакеты через `pip` не нужно.
Требования к версиям и альтернативные способы распаковки описаны в
[COMPRESSION.md](COMPRESSION.md).

## Содержимое

| Папка | Что внутри |
| --- | --- |
| `ExcelOutput/` | Игровые таблицы в JSON и TSV, включая подписи значений enum в полях `__enum`. |
| `ExcelOutput Numeric/` | Вариант таблиц с числовыми значениями enum без дополнительных подписей `__enum`. |
| `BinOutput/` | Выгрузка protobuf-таблиц и индексы бинарных групп. |
| `BinOutput Obfuscated/` | Альтернативная выгрузка BinOutput с обфусцированными именами. |
| `TextMap/` | Тексты локализации в JSON и TSV, исходные и декодированные материалы. |
| `MappedTextMap/` | Сопоставления текстовых ключей, хешей и переводов; объединённые выгрузки. |
| `CrossReferences/` | Ссылки на таблицы и тексты, статистика обращений и база `references.sqlite3`. |
| `Proto/` | Структуры protobuf из APK и IL2CPP, включая файлы дескрипторов. |
| `IL2CPP/` | `global-metadata.dat`, `script.json`, `il2cpp.h`, библиотеки ARMv7 и ARM64, строки и материалы по отдельным методам. |
| `DummyDll/` | Dummy DLL со структурой сборок и типов для анализа. |
| `Dump/` | Дамп типов и методов `dump.cs`. |
| `Gameplay/` | Примеры игровых данных и фрагменты дизассемблированного ARM64-кода. |
| `Other/` | Каталоги ресурсов, манифесты, аудио, субтитры, enum, настройки клиента и feature flags. |

В `TextMap/` представлены языки: **английский, корейский, японский,
традиционный китайский, немецкий, французский, испанский и тайский**.

Исходные пути, размеры и контрольные суммы находятся в
[`compressed-files.json`](compressed-files.json). Скрипт
[`restore-large-files.py`](restore-large-files.py) использует этот список
для восстановления и проверки данных.





сырник лох
