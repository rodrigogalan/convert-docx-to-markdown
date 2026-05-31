# DOCX to Markdown Converter
This project provides a solution to convert DOCX files to Markdown format. It was created to facilitate the migration of documents to more collaborative and easily editable formats.

## How to Use
1. Clone the repository: `git clone https://github.com/rodrigogalan/convert_docx_to_markdown`
2. Navigate to the project directory: `cd convert_docx_to_markdown`
3. Run the conversion script: `./convert_docx_to_markdown /path/to/your/docx/files`

## Motivation
The inspiration for this project came from the need to migrate notes from OneNote to Obsidian. OneNote is a powerful tool for note-taking, but I found that Obsidian offered a more flexible and efficient way to manage and link my notes. This project was created to facilitate this migration process, allowing me to convert my existing OneNote documents into a format that can be easily imported into Obsidian.

I had to first export the notes from OneNote to the DOC format. Afterwards, I used Microsoft Word to save these notes in the DOCX format. This two-step process was necessary because the direct export from OneNote to DOCX was not working as expected.

## Limitations

- **Spanish language only**: the script removes date and time lines automatically inserted by OneNote (e.g. `lunes, 3 de marzo de 2024`). This pattern only matches Spanish-locale exports. Notes exported from OneNote in other languages will retain those lines.

- **Blockquotes converted to code blocks**: OneNote exports code and commands as blockquotes (`>`). The script converts all blockquotes to `bash` code blocks to handle this. If your documents contain actual Markdown blockquotes, they will be incorrectly converted to code blocks.
