Groq Lite is a streamlined AI chat client built with SwiftUI. It is designed to provide a fast, responsive interface for interacting with Large Language Models via the Groq API. The project is optimized for Swift Playgrounds on iPad and iPhone, making it accessible for mobile development and daily use.

Key Features
Performance: Uses Groq’s hardware acceleration to provide near-instant text generation.

Native Design: Built entirely with SwiftUI components for a clean and responsive user experience.

Model Support: Configured to use the Llama 3.3 70B model by default, offering high-level reasoning and conversation capabilities.

Direct Access: Connects directly to the API, bypassing the restrictions often found in standard consumer AI applications.

Setup Instructions
To get this running on your device:

Environment: Open Swift Playgrounds on an iPad or Mac.

Code: Create a new app project and replace the contents of the main file with the code provided in this repository.

API Key: Obtain a key from the Groq Cloud console.

Configuration: Locate the apiKey variable in the source code and insert your key between the quotation marks.

Technical Details
The application sends POST requests to the Groq API endpoint. It handles message history as an array of dictionaries, allowing the model to maintain context during a conversation. The UI uses an observable view model to manage the state of the chat and handle asynchronous network calls.

Safety Note
Please ensure that you do not upload your actual API key when pushing changes to a public repository. Use a placeholder in the code to keep your account secure.
