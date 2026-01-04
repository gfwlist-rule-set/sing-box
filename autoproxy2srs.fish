#!/bin/fish

set REGEX_DOMAINS
set SUFFIX_DOMAINS

set REGEX_DOMAINS_INV
set SUFFIX_DOMAINS_INV

function DEDUPLICATE
	for A in $argv
		echo $A
	end | sort | uniq
end

function WRAP
	for A in (DEDUPLICATE $argv)
		echo "\"$A\""
	end
end

function CONVERT
	set DOMAIN (string replace --regex '/.*' '' $argv[1])
	if string match -q --regex '\*' $DOMAIN
		set DOMAIN (string replace -a '.' '\\\\.' $DOMAIN)
		set DOMAIN (string replace -a '*' '.*' $DOMAIN)
		set -a $argv[3] $DOMAIN
	else
		set -a $argv[2] $DOMAIN
	end
end

function TRANSFORM
	cat $argv[1] | base64 -d | while read -l LINE
		switch $LINE
		case '||*'
			set DOMAIN (string replace --regex '^\\|\\|' '' $LINE)
			CONVERT $DOMAIN SUFFIX_DOMAINS REGEX_DOMAINS
		case '|*://*/'
			set DOMAIN (string replace --regex '^\\|.*://' '' $LINE)
			CONVERT $DOMAIN SUFFIX_DOMAINS REGEX_DOMAINS
		case '@@||*'
			set DOMAIN (string replace --regex '^@@\\|\\|' '' $LINE)
			CONVERT $DOMAIN SUFFIX_DOMAINS_INV REGEX_DOMAINS_INV
		case '.*'
			CONVERT $DOMAIN SUFFIX_DOMAINS REGEX_DOMAINS
		end
	end

	echo "{"
	echo "\"version\": 1,"
	echo "\"rules\": ["
	echo "{\"type\": \"logical\", \"mode\": \"and\", \"rules\": ["
		echo "{\"type\": \"logical\", \"mode\": \"or\", \"invert\": true, \"rules\": ["
			echo "{\"domain_suffix\": [$(string join ',' $(WRAP $SUFFIX_DOMAINS_INV))]},"
			echo "{\"domain_regex\": [$(string join ',' $(WRAP $REGEX_DOMAINS_INV))]}"
		echo "]},"
		echo "{\"type\": \"logical\", \"mode\": \"or\", \"rules\": ["
			echo "{\"domain_suffix\": [$(string join ',' $(WRAP $SUFFIX_DOMAINS))]},"
			echo "{\"domain_regex\": [$(string join ',' $(WRAP $REGEX_DOMAINS))]}"
		echo "]}"
	echo "]}]}"
end

TRANSFORM $argv[1] > $argv[2].srs.json

sing-box rule-set compile -o $argv[2].srs $argv[2].srs.json
