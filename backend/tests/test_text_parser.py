"""
Tests for text parsing utilities (hashtags and mentions extraction).
"""
import pytest
from app.utils.text_parser import extract_hashtags, extract_mentions


class TestHashtagExtraction:
    """Tests for hashtag extraction functionality."""

    def test_extract_single_hashtag(self):
        """Test extraction of a single hashtag."""
        text = "This is a post with #Python"
        result = extract_hashtags(text)
        assert result == ["python"]

    def test_extract_multiple_hashtags(self):
        """Test extraction of multiple hashtags."""
        text = "Learning #Python and #FastAPI is fun! #WebDev"
        result = extract_hashtags(text)
        assert set(result) == {"python", "fastapi", "webdev"}

    def test_extract_hashtags_case_insensitive(self):
        """Test that hashtags are normalized to lowercase."""
        text = "#Python #PYTHON #python"
        result = extract_hashtags(text)
        assert result == ["python"]

    def test_hashtag_with_underscores(self):
        """Test extraction of hashtags with underscores."""
        text = "Check out #web_development and #machine_learning"
        result = extract_hashtags(text)
        assert set(result) == {"web_development", "machine_learning"}

    def test_hashtag_starting_with_underscore(self):
        """Test hashtags that start with underscore."""
        text = "This is #_private content"
        result = extract_hashtags(text)
        assert result == ["_private"]

    def test_hashtag_with_numbers(self):
        """Test hashtags containing numbers."""
        text = "Welcome to #Python3 and #Web2Point0"
        result = extract_hashtags(text)
        assert set(result) == {"python3", "web2point0"}

    def test_invalid_hashtag_starting_with_number(self):
        """Test that hashtags starting with numbers are not extracted."""
        text = "This #123test should not be extracted"
        result = extract_hashtags(text)
        assert result == []

    def test_hashtag_followed_by_punctuation(self):
        """Test hashtags followed by punctuation marks."""
        text = "Check this out! #Python, #FastAPI. #WebDev?"
        result = extract_hashtags(text)
        assert set(result) == {"python", "fastapi", "webdev"}

    def test_hashtag_at_start_of_text(self):
        """Test hashtag at the beginning of text."""
        text = "#Python is amazing"
        result = extract_hashtags(text)
        assert result == ["python"]

    def test_hashtag_at_end_of_text(self):
        """Test hashtag at the end of text."""
        text = "I love programming with #Python"
        result = extract_hashtags(text)
        assert result == ["python"]

    def test_empty_text(self):
        """Test extraction from empty text."""
        text = ""
        result = extract_hashtags(text)
        assert result == []

    def test_text_without_hashtags(self):
        """Test text without any hashtags."""
        text = "This is a regular post without hashtags"
        result = extract_hashtags(text)
        assert result == []

    def test_hashtag_with_special_characters(self):
        """Test that hashtags with special characters are properly handled."""
        text = "Check #test-case and #hello@world"
        result = extract_hashtags(text)
        # Only the part before special char should be extracted
        assert set(result) == {"test", "hello"}

    def test_hashtag_in_url_like_text(self):
        """Test hashtags in URL-like contexts."""
        text = "Visit https://example.com#section for #Python resources"
        result = extract_hashtags(text)
        assert set(result) == {"section", "python"}


class TestMentionExtraction:
    """Tests for mention extraction functionality."""

    def test_extract_single_mention(self):
        """Test extraction of a single mention."""
        text = "Hello @alice, how are you?"
        result = extract_mentions(text)
        assert result == ["alice"]

    def test_extract_multiple_mentions(self):
        """Test extraction of multiple mentions."""
        text = "Hey @alice and @bob, check this out! cc: @charlie"
        result = extract_mentions(text)
        assert set(result) == {"alice", "bob", "charlie"}

    def test_extract_mentions_case_insensitive(self):
        """Test that mentions are normalized to lowercase."""
        text = "@Alice @ALICE @alice"
        result = extract_mentions(text)
        assert result == ["alice"]

    def test_mention_with_underscores(self):
        """Test extraction of mentions with underscores."""
        text = "Thanks @john_doe and @jane_smith"
        result = extract_mentions(text)
        assert set(result) == {"john_doe", "jane_smith"}

    def test_mention_starting_with_underscore(self):
        """Test mentions that start with underscore."""
        text = "Follow @_private_account"
        result = extract_mentions(text)
        assert result == ["_private_account"]

    def test_mention_with_numbers(self):
        """Test mentions containing numbers."""
        text = "Check out @user123 and @test_user_2"
        result = extract_mentions(text)
        assert set(result) == {"user123", "test_user_2"}

    def test_invalid_mention_starting_with_number(self):
        """Test that mentions starting with numbers are not extracted."""
        text = "This @123user should not be extracted"
        result = extract_mentions(text)
        assert result == []

    def test_mention_followed_by_punctuation(self):
        """Test mentions followed by punctuation marks."""
        text = "Hello @alice! How are you, @bob? Thanks @charlie."
        result = extract_mentions(text)
        assert set(result) == {"alice", "bob", "charlie"}

    def test_mention_at_start_of_text(self):
        """Test mention at the beginning of text."""
        text = "@alice this is for you"
        result = extract_mentions(text)
        assert result == ["alice"]

    def test_mention_at_end_of_text(self):
        """Test mention at the end of text."""
        text = "This is a message for @alice"
        result = extract_mentions(text)
        assert result == ["alice"]

    def test_empty_text(self):
        """Test extraction from empty text."""
        text = ""
        result = extract_mentions(text)
        assert result == []

    def test_text_without_mentions(self):
        """Test text without any mentions."""
        text = "This is a regular post without mentions"
        result = extract_mentions(text)
        assert result == []

    def test_mention_with_special_characters(self):
        """Test that mentions with special characters are properly handled."""
        text = "Check @test-case and @hello@world"
        result = extract_mentions(text)
        # The full valid username parts should be extracted
        # @hello@world extracts both 'hello' and 'world' as '@hello' and '@world' are both valid
        assert set(result) == {"test", "hello", "world"}

    def test_mention_in_email_like_text(self):
        """Test mentions in email-like contexts."""
        text = "Contact john@example.com or @john_doe"
        result = extract_mentions(text)
        # Should extract both 'example' from email and 'john_doe' from mention
        # because @example.com matches the mention pattern
        assert set(result) == {"example", "john_doe"}


class TestCombinedExtraction:
    """Tests for texts containing both hashtags and mentions."""

    def test_hashtags_and_mentions_together(self):
        """Test text with both hashtags and mentions."""
        text = "Hey @alice, check out this #Python tutorial!"
        hashtags = extract_hashtags(text)
        mentions = extract_mentions(text)
        assert hashtags == ["python"]
        assert mentions == ["alice"]

    def test_multiple_hashtags_and_mentions(self):
        """Test text with multiple hashtags and mentions."""
        text = "Great work @alice and @bob on the #Python #FastAPI project!"
        hashtags = extract_hashtags(text)
        mentions = extract_mentions(text)
        assert set(hashtags) == {"python", "fastapi"}
        assert set(mentions) == {"alice", "bob"}

    def test_mixed_order(self):
        """Test hashtags and mentions in mixed order."""
        text = "#Python @alice #WebDev @bob learned something new!"
        hashtags = extract_hashtags(text)
        mentions = extract_mentions(text)
        assert set(hashtags) == {"python", "webdev"}
        assert set(mentions) == {"alice", "bob"}
