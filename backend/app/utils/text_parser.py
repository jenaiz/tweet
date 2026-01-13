"""
Text parsing utilities for hashtags and mentions
"""
import re
from typing import List


def extract_hashtags(text: str) -> List[str]:
    """
    Extract hashtags from text
    
    Args:
        text: Text to parse
        
    Returns:
        List of unique hashtags (without the # symbol, lowercase)
        
    Examples:
        >>> extract_hashtags("Hello #Python and #FastAPI!")
        ['python', 'fastapi']
        >>> extract_hashtags("No hashtags here")
        []
    """
    # Match hashtags: # followed by alphanumeric characters and underscores
    # Must start with a letter or underscore (not a number)
    pattern = r'#([A-Za-z_][A-Za-z0-9_]*)'
    hashtags = re.findall(pattern, text)
    
    # Return unique hashtags in lowercase
    return list(set(tag.lower() for tag in hashtags))


def extract_mentions(text: str) -> List[str]:
    """
    Extract username mentions from text
    
    Args:
        text: Text to parse
        
    Returns:
        List of unique usernames (without the @ symbol, lowercase)
        
    Examples:
        >>> extract_mentions("Hello @john and @jane!")
        ['john', 'jane']
        >>> extract_mentions("No mentions here")
        []
    """
    # Match mentions: @ followed by alphanumeric characters and underscores
    # Must start with a letter or underscore (not a number)
    pattern = r'@([A-Za-z_][A-Za-z0-9_]*)'
    mentions = re.findall(pattern, text)
    
    # Return unique mentions in lowercase
    return list(set(username.lower() for username in mentions))


def highlight_hashtags_and_mentions(text: str) -> str:
    """
    Replace hashtags and mentions with markdown links (for potential future use)
    
    Args:
        text: Text to process
        
    Returns:
        Text with hashtags and mentions highlighted
        
    Example:
        >>> highlight_hashtags_and_mentions("Check #Python and @john")
        'Check [#Python](#Python) and [@john](@john)'
    """
    # Highlight hashtags
    text = re.sub(
        r'#([A-Za-z_][A-Za-z0-9_]*)',
        r'[#\1](#\1)',
        text
    )
    
    # Highlight mentions
    text = re.sub(
        r'@([A-Za-z_][A-Za-z0-9_]*)',
        r'[@\1](@\1)',
        text
    )
    
    return text
