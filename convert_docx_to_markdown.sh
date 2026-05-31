#!/bin/bash
#
# Convert al docx documents from a directory to markdown

# Colour global variables
readonly REDCOLOUR="\e[0;31m\033[1m"
readonly ENDCOLOUR="\033[0m\e[0m"

#######################################
# Creates an error message
# Arguments:
#   None
# Outputs:
#   Error message in stderr
#######################################
err(){
  echo -e "[$(date +"%m-%d-%Y %H:%M:%S")]: ${REDCOLOUR}$*${ENDCOLOUR}" >&2
}

#######################################
# Show the help panel
# Arguments:
#   None
# Outputs:
#   Show help panel
# Return:
#   Return 0
#######################################
help_panel(){
  cat <<EOF
SYNOPSIS
  $(basename "$0") [OPTION] DIRECTORY

DESCRIPTION
  Convert al docx documents from a directory to markdown

DIRECTORY
  Specifies the path to the directory where the script will be executed. This argument is mandatory.

OPTIONS
  ○  -h:
    Display the help pannel.

EOF
  exit 0
}

# Main function
main(){

  while getopts ":h" arg; do
    case "${arg}" in
      h) help_panel ;;
      *)
        err "${OPTARG} invalid option"
        help_panel
        ;;
    esac
  done
  shift "$((OPTIND-1))"

  local directory=$1

  if [ -z "$directory" ]; then
    err "Directory must be specified"
    help_panel
  fi

  if ! [ -d "$directory" ]; then
    err "$directory is not a directory"
    help_panel
  fi

  if ! command -v pandoc &>/dev/null; then
    err "pandoc is not installed or not in PATH"
    exit 1
  fi

  # Open subshell
  (
  cd "$directory"
  echo "The \".docx\" files in the folder $1 are to be converted to \".md\""
  # Use pandoc package to transform the files from docx to markdown-strict format
  shopt -s nullglob
  for file in *.docx; do
    echo -e "\t Converting $file"
    pandoc \
      --wrap=none `# does not wrap lines` \
      --extract-media="./attachments/${file//docx/md}" `# Extract media to directory` \
      --reference-links `# Create more legible links` \
      -f docx `# Input format` \
      -t gfm+pipe_tables `# Output format` \
      -o "${file//docx/md}" `# Output file` \
      "$file" `# Input file`
  done

  for file in *.md; do
    sed -i '
      s/\xc2\xa0/ /g
      /^ *$/ d
      s/ *$//g

      /^>$/ {d}

      # OneNote (Spanish locale) inserts date and time lines on export
      /^\(lunes\|martes\|miércoles\|jueves\|viernes\|sábado\|domingo\), [0-9]\{1,2\} de \(enero\|febrero\|marzo\|abril\|mayo\|junio\|julio\|agosto\|septiembre\|octubre\|noviembre\|diciembre\) de [0-9]\{4\}$/ {d}
      /^[0-9]\{1,2\}:[0-9]\{2\}$/ {d}

      # pandoc leaves some tables as raw HTML; convert them to Markdown pipe tables
      /^<table>$/,/^<\/table>$/{ # Table pattern
        /<table>/ d
        /<\/table>/ d

        /<thead>/,/<\/thead>/ {
          /<thead>/ d
          /<\/thead>/ d
          /<tr/ d
          /<\/tr>/ d

          :loop_thead
          N
          /<\/th>$/ b loop_thead
          s/<th>//g
          s|</th>||g
          s|\n</tr>||

          h
          s/\n/|/g
          s/[^|]*/<!-- -->/g
          s/^/|/g
          s/$/|/g
          p

          g
          s/\n/|/g
          s/[^|]*/:-------:/g
          s/^/|/g
          s/$/|/g
          s/\n//g
          p

          g
          s/^/|/g
          s/$/|/g
          s/\n/|/g
        }

        # tbody rows
        /<tbody>/,/<\/tbody>/ {
          /<tbody>/ d
          /<\/tbody>/ d
          /<tr/,/<\/tr>/ {
            /<tr.*/ d
            s:<td>:|:
            s;<th>;|;
            :loop_tbody
            N
            s;</th>\n<th>;|; ; s;</td>\n<td>;|;
            s;</th>\n</tr>;|; ; s;</td>\n</tr>;|;
            t loop_tbody
            P
            D
          }
        }
      }

      # Strip leading blank lines
      /./,$!{
        d
      }
    ' "${file//docx/md}"

    sed -i '
      # OneNote exports code/commands as blockquotes; convert to fenced code blocks
      /^> / {
        /^> *$/ d
        i ```bash
        s/^> \?//
        :loop
        /^> *$/ d
        n
        s/^> \?//
        t loop
        i ```
      }

      # Inline paragraph breaks inside table cells
      /<p>/ {
        N
        s|</p>\n<p>| <br> |
      }
    ' "${file//docx/md}"

    sed -i '
      # pandoc escapes special chars in code blocks; undo that
      /^```bash/,/```/ {
        s/\\</</g
        s/\\>/>/g
        s/\\#/#/g
        s/\\!/!/g
        s/\\_/_/g
        s/\\~/~/g
        s/\\-/-/g
        s/\\+/+/g
        s/\\=/=/g
        s/\\\&/\&/g
        s/\\)/\)/g
        s/\\(/\(/g
        s/\\\[/\[/g
        s/\\\]/\]/g
        s/\\\*/*/g
        s/\\\\/\\/g
      }

      s|<p>||g
      s|</p>||g
    ' "${file//docx/md}"

  done
  )
}

main "$@"